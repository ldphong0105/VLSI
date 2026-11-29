"""Independent algorithm and register-schedule checks; NOT HDL simulation.

Run: python scripts/verify_models.py
Optional: --vectors Testbench/vectors/exhaustive (hex input/expected files).
Only the Verilog testbench run with an HDL simulator validates the actual DUT.
"""
from pathlib import Path
import argparse

INF = 31
BRANCHES = ((0,1,0,1), (2,3,4,5), (0,1,2,3), (2,3,6,7))
EXPECTED_SYMBOLS = (0,3,3,0,2,1,1,2)


def encode(word):
    state = encoded = 0
    for bit in range(7, -1, -1):
        u = (word >> bit) & 1
        m1, m2 = state >> 1, state & 1
        encoded = (encoded << 2) | ((u ^ m1 ^ m2) << 1) | (u ^ m2)
        state = (u << 1) | m1
    return encoded


def reference(received):
    """Register-exchange reference, equations derived from destination encoding."""
    pm, paths = [0, 1000, 1000, 1000], [0] * 4
    for k in range(8):
        r = (received >> (14 - 2*k)) & 3
        next_pm, next_paths = [], []
        for destination in range(4):
            u, m1 = destination >> 1, destination & 1
            a, b = m1 << 1, (m1 << 1) | 1
            c_a = ((u ^ m1) << 1) | u
            c_b = ((u ^ m1 ^ 1) << 1) | (u ^ 1)
            ca, cb = pm[a] + (r ^ c_a).bit_count(), pm[b] + (r ^ c_b).bit_count()
            source, metric = (a, ca) if ca <= cb else (b, cb)
            next_pm.append(metric)
            next_paths.append(((paths[source] << 1) | u) & 255)
        pm, paths = next_pm, next_paths
    best = min(range(4), key=lambda j: pm[j])
    return paths[best], pm[best]


class RegisterSchedule:
    """Python transcription of the chosen RTL edge schedule, not an HDL interpreter."""
    def __init__(self):
        self.reset()

    def reset(self):
        self.state, self.word, self.k, self.ptr = 'IDLE', 0, 0, 7
        self.pm, self.bm = [0, INF, INF, INF], [0]*8
        self.candidates, self.memory = [(INF, INF)]*4, [0]*4
        self.tb = self.decoded = self.output = self.done = 0

    def edge(self, enable=False, data=0, rstn=True):
        if not rstn:
            self.reset()
            return
        self.done = 0
        if self.state == 'IDLE':
            if enable:
                self.word, self.pm, self.k, self.ptr = data, [0,INF,INF,INF], 0, 7
                self.decoded, self.state = 0, 'LOAD_HD'
        elif self.state == 'LOAD_HD':
            symbol = (self.word >> (14-2*self.k)) & 3
            self.bm = [(symbol ^ c).bit_count() for c in EXPECTED_SYMBOLS]
            self.state = 'ADD_HD'
        elif self.state == 'ADD_HD':
            def add(p,b): return INF if p == INF else p+b
            self.candidates = [(add(self.pm[a],self.bm[ha]),add(self.pm[b],self.bm[hb]))
                               for a,b,ha,hb in BRANCHES]
            self.state = 'WRITE_PATH'
        elif self.state == 'WRITE_PATH':
            self.pm = [min(a,b) for a,b in self.candidates]
            ds = [int(a>b) for a,b in self.candidates]
            self.memory = [(p>>1)|(d<<7) for p,d in zip(self.memory,ds)]
            if self.k == 7: self.state = 'BEST_STATE'
            else: self.k += 1; self.state = 'LOAD_HD'
        elif self.state == 'BEST_STATE':
            self.tb = min(range(4),key=lambda j:self.pm[j])
            self.ptr, self.state = 7, 'TRACEBACK'
        elif self.state == 'TRACEBACK':
            d = (self.memory[self.tb] >> self.ptr) & 1
            position = 7-self.ptr
            self.decoded = (self.decoded & ~(1<<position)) | ((self.tb>>1)<<position)
            self.tb = ((self.tb & 1)<<1)|d
            if self.ptr == 0: self.state = 'OUTPUT'
            else: self.ptr -= 1
        elif self.state == 'OUTPUT':
            self.output, self.done, self.state = self.decoded, 1, 'IDLE'
        else:
            raise AssertionError('invalid model state')


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--vectors', type=Path)
    args = parser.parse_args()
    codebook = [encode(i) for i in range(256)]
    assert len(set(codebook)) == 256 and codebook[0xB2] == 0xE17E
    for i,c in enumerate(codebook): assert reference(c) == (i,0)
    dut = RegisterSchedule()
    expected_values = []
    for word in range(65536):
        expected, minimum = reference(word)
        # Independent full codebook establishes the minimum without Viterbi recurrence.
        distances = [(word ^ c).bit_count() for c in codebook]
        assert minimum == min(distances) == distances[expected], hex(word)
        expected_values.append(expected)
        old_output = dut.output
        dut.edge(True,word)
        assert dut.state == 'LOAD_HD' and dut.done == 0
        for cycle in range(1,35):
            dut.edge(enable=(cycle%3 == 0),data=word ^ 0xA5C3)
            if cycle<34: assert dut.done == 0 and dut.output == old_output
            else: assert dut.done == 1 and dut.output == expected and dut.tb == 0
        dut.edge(False)
        assert dut.done == 0
    for offset in range(34):
        dut.edge(True,0xE17E)
        for _ in range(offset): dut.edge()
        dut.reset()
        assert dut.output == dut.done == 0
        for _ in range(36): dut.edge(); assert dut.done == 0
    dut.reset()
    for word in (0xE17E,0x0000,0xFFFF):
        dut.edge(True,word)
        for i in range(34): dut.edge(True,word ^ 0x19CF)
        assert dut.done and dut.output == reference(word)[0]
    dut.edge(False); assert not dut.done
    if args.vectors:
        args.vectors.mkdir(parents=True,exist_ok=True)
        (args.vectors/'input.hex').write_text(''.join(f'{i:04X}\n' for i in range(65536)),encoding='ascii')
        (args.vectors/'expected.hex').write_text(''.join(f'{v:02X}\n' for v in expected_values),encoding='ascii')
    print('PASS: Python reference and register-schedule models: 65536 words, 256 clean codewords,')
    print('      nearest-codeword minimum, 34-cycle latency, held enable, 34 reset-abort positions.')
    print('LIMITATION: this does NOT run Verilog, establish HDL testbench pass, or measure coverage/PPA.')


if __name__ == '__main__':
    run()
