#ifndef HESTON_CUH
#define HESTON_CUH
#include "common.cuh"
#include "gamma.cuh"

struct HestonParams {
    double kappa, theta, sigma, rho, r;
    double S0, v0, T;
    int N, M;
};
#endif