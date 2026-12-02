#include "heston.cuh"

__global__ void heston_euler_kernel(HestonParams p, double* d_payoff, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M) return;
    curandState st; init_curand(&st, seed, idx);
    double S = p.S0, v = p.v0;
    double dt = p.T / p.N;
    double sdt = sqrt(dt);
    double rho2 = 1.0 - p.rho * p.rho;
    for (int n = 0; n < p.N; ++n) {
        double g1 = curand_normal(&st);
        double g2 = curand_normal(&st);
        double Z = p.rho * g1 + sqrt(rho2) * g2;
        S = S * (1.0 + p.r * dt + sqrt(v) * sdt * Z);
        double vn = v + p.kappa * (p.theta - v) * dt + p.sigma * sqrt(v) * sdt * g1;
        v = dmax(vn, 0.0);
    }
    d_payoff[idx] = dmax(S - 1.0, 0.0);
}

void launch_heston_euler(const HestonParams& p, double* d_payoff, unsigned long seed) {
    int threads = 256;
    int blocks = (p.M + threads - 1) / threads;
    heston_euler_kernel<<<blocks, threads>>>(p, d_payoff, seed);
}