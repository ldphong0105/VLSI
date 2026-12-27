`timescale 1ns/1ps
`default_nettype none
module tb_viterbi_units;
    reg clk=0,rstn=0,bmu_en=0,acs_en=0,pmu_en=0,load=0,tbu_en=0,tx_init=0,acs_pm_en=0;
    reg [1:0] symbol=0,bma=0,bmb=0,best=0;
    reg [4:0] pa=0,pb=0,s0=0,s1=0,s2=0,s3=0;
    reg [3:0] decisions=0;
    reg [2:0] ptr=0;
    wire [1:0] h1,h2,h3,h4,h5,h6,h7,h8,state;
    wire [4:0] result;
    wire decision;
    wire [7:0] p0,p1,p2,p3;
    wire [1:0] selected;
    integer r,a,b,x,y,k,j,mask,mn,idx,va,vb,expected,checks=0;
    reg [7:0] history[0:3];
    reg [1:0] old_state;
    bmu u_bmu(.clk(clk),.rstn(rstn),.bmu_en(bmu_en),.in_data(symbol),
        .h1(h1),.h2(h2),.h3(h3),.h4(h4),.h5(h5),.h6(h6),.h7(h7),.h8(h8));
    acs_butterfly #(.INIT_PM(5'd31)) u_acs(
        .clk(clk),.rstn(rstn),.transaction_init(tx_init),.acs_en(acs_en),.pmu_en(acs_pm_en),
        .sum_h_ina(pa),.sum_h_inb(pb),.h_a(bma),.h_b(bmb),.pm_out(result),.sur_h_out(decision));
    pmu u_pmu(.clk(clk),.rstn(rstn),.pmu_en(pmu_en),
        .p0_in(decisions[0]),.p1_in(decisions[1]),.p2_in(decisions[2]),.p3_in(decisions[3]),
        .p0(p0),.p1(p1),.p2(p2),.p3(p3));
    tbd u_tbd(.sta0(s0),.sta1(s1),.sta2(s2),.sta3(s3),.best_state(selected));
    tbu u_tbu(.clk(clk),.rstn(rstn),.tbu_load_state(load),.tbu_en(tbu_en),
        .best_state(best),.trace_ptr(ptr),.p0(p0),.p1(p1),.p2(p2),.p3(p3),.tb_reg(state));
    always #2.5 clk=~clk;
    task fail;
        input [1023:0] reason;
        begin $display("FAIL: units %0s at %0t",reason,$time); $finish; end
    endtask
    task step;
        begin @(posedge clk); #0.01; @(negedge clk); end
    endtask
    function integer hd;
        input [1:0] aa,bb;
        begin hd=(aa[0]!=bb[0])+(aa[1]!=bb[1]); end
    endfunction
    function [4:0] test_metric;
        input integer number;
        begin
            case (number)
                0:test_metric=0;1:test_metric=1;2:test_metric=16;default:test_metric=31;
            endcase
        end
    endfunction
    initial begin
        #0.1;rstn=1;#0.1;rstn=0;#0.01;
        if ({p0,p1,p2,p3}!==32'd0 || state!==0 || result!==31 || decision!==0)
            fail("initial reset");
        @(negedge clk);rstn=1;
        bmu_en=1;
        for (r=0;r<4;r=r+1) begin
            symbol=r;step;
            if(h1!==hd(r,0)||h4!==hd(r,0)||h2!==hd(r,3)||h3!==hd(r,3)||
               h5!==hd(r,2)||h8!==hd(r,2)||h6!==hd(r,1)||h7!==hd(r,1)) fail("BMU lookup");
            checks=checks+1;
        end
        bmu_en=0;symbol=0;step;if(h1!==2 || h2!==0)fail("BMU hold");
        acs_en=1;acs_pm_en=1;
        for (a=0;a<18;a=a+1) for (b=0;b<18;b=b+1)
          for (x=0;x<3;x=x+1) for (y=0;y<3;y=y+1) begin
            pa=(a==17)?31:a;pb=(b==17)?31:b;bma=x;bmb=y;
            va=(pa==31)?31:pa+x;vb=(pb==31)?31:pb+y;
            expected=(va<=vb)?va:vb;step;step;
            if(result!==expected || decision!==(va>vb)) fail("ACS candidate/INF/tie");
            checks=checks+1;
          end
        // Cover cand_a > 31 and cand_b > 31 saturation to INF, plus transaction_init
        pa=30;pb=30;bma=2;bmb=2;step;step;
        if(result!==31 || decision!==0) fail("ACS cand>31 saturation");
        checks=checks+1;
        acs_en=0;acs_pm_en=0;pa=0;pb=0;bma=0;bmb=0;step;
        if(result!==31 || decision!==0)fail("ACS hold");
        tx_init=1;step;tx_init=0;
        if(result!==31) fail("ACS tx_init");
        // All patterns of strict winners/ties from a set including INF and max finite PM.
        for (mask=0;mask<256;mask=mask+1) begin
            s0=test_metric(mask%4);s1=test_metric((mask/4)%4);
            s2=test_metric((mask/16)%4);s3=test_metric((mask/64)%4);
            mn=s0;idx=0;
            if(s1<mn)begin mn=s1;idx=1;end
            if(s2<mn)begin mn=s2;idx=2;end
            if(s3<mn)begin mn=s3;idx=3;end
            #0.01;if(selected!==idx[1:0])fail("TBD priority/minimum");
            checks=checks+1;
        end
        pmu_en=1;
        for(j=0;j<4;j=j+1)history[j]=0;
        for(k=0;k<8;k=k+1)begin
            decisions=(4'hB^k);
            for(j=0;j<4;j=j+1)history[j]={decisions[j],history[j][7:1]};
            step;
            if(p0!==history[0]||p1!==history[1]||p2!==history[2]||p3!==history[3])fail("PMU shift");
            checks=checks+1;
        end
        pmu_en=0;decisions=~decisions;step;
        if(p0!==history[0]||p1!==history[1]||p2!==history[2]||p3!==history[3])fail("PMU hold");
        for(j=0;j<4;j=j+1)for(k=0;k<8;k=k+1)begin
            load=1;tbu_en=0;best=j;ptr=k;step;
            if(state!==j[1:0])fail("TBU load");
            load=0;tbu_en=1;expected=((j&1)<<1)|((history[j]>>k)&1);step;
            if(state!==expected[1:0])fail("TBU predecessor/read");
            tbu_en=0;old_state=state;best=~best;step;
            if(state!==old_state)fail("TBU hold");
            checks=checks+1;
        end
        // Explicit implementation decision: load wins when load and step coincide.
        load=1;tbu_en=1;best=2'd3;step;if(state!==3)fail("TBU load priority");
        load=0;tbu_en=0;
        #0.2;rstn=0;#0.01;
        if({h1,h2,h3,h4,h5,h6,h7,h8}!==16'd0 || {p0,p1,p2,p3}!==32'd0 ||
           result!==31 || decision!==0 || state!==0)fail("asynchronous reset all units");
        $display("PASS: tb_viterbi_units checks=%0d",checks);$finish;
    end
    initial begin #100000;fail("unit watchdog");end
endmodule
`default_nettype wire
