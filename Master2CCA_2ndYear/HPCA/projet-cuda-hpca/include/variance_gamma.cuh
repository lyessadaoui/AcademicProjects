#ifndef VARIANCE_GAMMA_CUH
#define VARIANCE_GAMMA_CUH
#include "common.cuh"
#include "gamma.cuh"

struct VGParams {
    double kappa, theta, sigma, T;
    int N, M;
};

__device__ __forceinline__ double simulate_VG(VGParams p, curandState* st) {
    double dt = p.T / p.N;
    double X = 0.0;
    double w = log(1.0 - p.theta * p.kappa - 0.5 * p.kappa * p.sigma * p.sigma) / p.kappa;
    for (int i = 0; i < p.N; ++i) {
        double a = dt / p.kappa;
        double G = gamma_best(a, st);          // Algorithme 6.8/6.7
        double dS = p.kappa * G;               // Algorithme 6.11
        double Nn = curand_normal(st);
        X += p.sigma * Nn * sqrt(dS) + p.theta * dS;
    }
    return exp(w * p.T + X);
}
#endif