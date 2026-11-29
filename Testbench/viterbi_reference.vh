// Reference model: register-exchange paths, not the DUT's traceback memory.
// Include inside a testbench module. Pure Verilog-2001 testbench functions.
function [15:0] encode_word;
    input [7:0] information;
    integer k;
    reg m1,m2,u,c1,c2;
    reg [15:0] encoded;
    begin
        m1=0; m2=0; encoded=0;
        for (k=7;k>=0;k=k-1) begin
            u=information[k]; c1=u^m1^m2; c2=u^m2;
            encoded={encoded[13:0],c1,c2}; m2=m1; m1=u;
        end
        encode_word=encoded;
    end
endfunction

function [7:0] reference_decode;
    input [15:0] received;
    integer pm[0:3];
    integer next_pm[0:3];
    reg [7:0] path[0:3];
    reg [7:0] next_path[0:3];
    integer k,j,a,b,u,m1,c1,c2,ca,cb,best;
    reg [1:0] symbol;
    begin
        pm[0]=0; pm[1]=1000; pm[2]=1000; pm[3]=1000;
        for (j=0;j<4;j=j+1) path[j]=0;
        for (k=0;k<8;k=k+1) begin
            symbol=(received >> (14-2*k));
            for (j=0;j<4;j=j+1) begin
                // Destination {u,m1}; predecessors {m1,0} and {m1,1}.
                u=j/2; m1=j%2; a=2*m1; b=a+1;
                c1=u^m1; c2=u;
                ca=pm[a]+(symbol[1]!=c1)+(symbol[0]!=c2);
                c1=u^m1^1; c2=u^1;
                cb=pm[b]+(symbol[1]!=c1)+(symbol[0]!=c2);
                if (ca<=cb) begin
                    next_pm[j]=ca; next_path[j]=(path[a]<<1)|u;
                end else begin
                    next_pm[j]=cb; next_path[j]=(path[b]<<1)|u;
                end
            end
            for (j=0;j<4;j=j+1) begin pm[j]=next_pm[j]; path[j]=next_path[j]; end
        end
        best=0;
        for (j=1;j<4;j=j+1) if (pm[j]<pm[best]) best=j;
        reference_decode=path[best];
    end
endfunction
