#include "variance_gamma.cuh"

__global__ void vg_mc_kernel(VGParams p, double K, double* d_price, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M) return;
    curandState st; init_curand(&st, seed, idx);
    double ST = simulate_VG(p, &st);
    d_price[idx] = dmax(ST - K, 0.0);
}

void launch_vg_mc(const VGParams& p, double K, double* d_price, unsigned long seed) {
    int threads = 256;
    int blocks = (p.M + threads - 1) / threads;
    vg_mc_kernel<<<blocks, threads>>>(p, K, d_price, seed);
}