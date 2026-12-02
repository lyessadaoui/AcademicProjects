#include "heston.cuh"

__global__ void heston_almost_exact_kernel(HestonParams p, double* d_payoff, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M) return;
    curandState st; init_curand(&st, seed, idx);
    double dt = p.T / p.N;
    double sigma2 = p.sigma * p.sigma;
    double exp_k = exp(-p.kappa * dt);
    double k0 = -p.rho / p.sigma * p.kappa * p.theta * dt;
    double k1 = (p.rho * p.kappa / p.sigma - 0.5) * dt - p.rho / p.sigma;
    double k2 = p.rho / p.sigma;
    double logS = 0.0, v = p.v0;
    for (int n = 0; n < p.N; ++n) {
        double dcoef = 2.0 * p.kappa * p.theta / sigma2;
        double lambda = 2.0 * p.kappa * exp_k * v / (sigma2 * (1.0 - exp_k));
        unsigned int Np = curand_poisson(&st, lambda);
        double G = gamma_marsaglia_tsang(dcoef + Np, &st);
        double vn = (sigma2 * (1.0 - exp_k) / (2.0 * p.kappa)) * G;
        double g1 = curand_normal(&st);
        double g2 = curand_normal(&st);
        double Z = p.rho * g1 + sqrt(1.0 - p.rho * p.rho) * g2;
        logS += k0 + k1 * v + k2 * vn + sqrt((1.0 - p.rho * p.rho) * v * dt) * Z;
        v = vn;
    }
    d_payoff[idx] = dmax(exp(logS) - 1.0, 0.0);
}

void launch_heston_almost_exact(const HestonParams& p, double* d_payoff, unsigned long seed) {
    int threads = 256;
    int blocks = (p.M + threads - 1) / threads;
    heston_almost_exact_kernel<<<blocks, threads>>>(p, d_payoff, seed);
}