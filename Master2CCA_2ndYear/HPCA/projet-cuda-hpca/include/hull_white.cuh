#ifndef HULL_WHITE_CUH
#define HULL_WHITE_CUH
#include "common.cuh"

struct HWParams {
    double a, sigma, r0;
    double S1, S2, K;
    int N_paths, N_steps;
};

__device__ __forceinline__ double theta_HW(double t) {
    return (t < 5.0) ? (0.012 + 0.0014 * t) : (0.019 + 0.001 * (t - 5.0));
}

__device__ __forceinline__ double m_HW(HWParams p, double rs, double s, double t) {
    double dt = t - s;
    double em = exp(-p.a * dt);
    // intégrale \int_s^t e^{-a(t-u)} theta(u) du : trapèzes
    double th_s = theta_HW(s), th_t = theta_HW(t);
    double integral = 0.5 * (em * th_s + th_t) * dt;
    return rs * em + integral;
}

__device__ __forceinline__ double sigma_HW(HWParams p, double s, double t) {
    return sqrt(p.sigma * p.sigma * (1.0 - exp(-2.0 * p.a * (t - s))) / (2.0 * p.a));
}
#endif