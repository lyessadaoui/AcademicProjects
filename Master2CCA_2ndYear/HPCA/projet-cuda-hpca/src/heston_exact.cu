#include "heston.cuh"

__global__ void heston_exact_kernel(HestonParams p, double* d_payoff, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M) return;
    curandState st; init_curand(&st, seed, idx);
    double dt = p.T / p.N;
    double sigma2 = p.sigma * p.sigma;
    double exp_k = exp(-p.kappa * dt);
    double v = p.v0, vI = 0.0;
    for (int n = 0; n < p.N; ++n) {
        double dcoef = 2.0 * p.kappa * p.theta / sigma2;
        double lambda = 2.0 * p.kappa * exp_k * v / (sigma2 * (1.0 - exp_k));
        unsigned int Np = curand_poisson(&st, lambda);
        double alpha = dcoef + (double)Np;
        double G = gamma_marsaglia_tsang(alpha, &st);
        double vn = (sigma2 * (1.0 - exp_k) / (2.0 * p.kappa)) * G;
        vI += 0.5 * (v + vn) * dt;
        v = vn;
    }
    double int_sqrt_v_dW = (v - p.v0 - p.kappa * p.theta + p.kappa * vI) / p.sigma;
    double m = -0.5 * vI + p.rho * int_sqrt_v_dW;
    double Sigma2 = (1.0 - p.rho * p.rho) * vI;
    double G = curand_normal(&st);
    double S = exp(m + sqrt(dmax(Sigma2, 0.0)) * G);
    d_payoff[idx] = dmax(S - 1.0, 0.0);
}

void launch_heston_exact(const HestonParams& p, double* d_payoff, unsigned long seed) {
    int threads = 256;
    int blocks = (p.M + threads - 1) / threads;
    heston_exact_kernel<<<blocks, threads>>>(p, d_payoff, seed);
}