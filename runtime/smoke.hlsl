// Direct environment check. The separate demo pipeline always loads translated DXIL.
RWByteAddressBuffer result : register(u0);
[numthreads(1, 1, 1)]
void main() { result.Store(0, 0x1234abcd); }
