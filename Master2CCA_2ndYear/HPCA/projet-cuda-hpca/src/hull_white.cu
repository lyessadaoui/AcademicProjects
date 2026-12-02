#include "hull_white.cuh"

// Q1 : MC pour P(0,T) et f(0,T) sur T in [0,10]
__global__ void hw_bond_kernel(HWParams p, double* d_P, double* d_f, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.N_paths) return;
    curandState st; init_curand(&st, seed, idx);
    double dt = 10.0 / p.N_steps;
    double r = p.r0;
    double integral = 0.0;
    for (int n = 0; n < p.N_steps; ++n) {
        double t0 = n * dt, t1 = (n + 1) * dt;
        double G = curand_normal(&st);
        double r_next = m_HW(p, r, t0, t1) + sigma_HW(p, t0, t1) * G;
        integral += 0.5 * (r + r_next) * dt;
        r = r_next;
    }
    d_P[idx] = exp(-integral);
    // f(0,T) nécessite une étape séparée (dérivée de P)
    d_f[idx] = 0.0;
}

// Q2a : récupération de theta
__global__ void recover_theta_kernel(const double* d_P, const double* d_f,
                                     double* d_theta, int nT, double a, double sigma) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i == 0 || i >= nT - 1) return;
    double h = 10.0 / (nT - 1);
    double T = i * h;
    double dTf = (d_f[i+1] - d_f[i-1]) / (2.0 * h);
    d_theta[i] = dTf + a * d_f[i] + sigma * sigma * (1.0 - exp(-2.0 * a * T)) / (2.0 * a);
}

// Q2b : prix ZBC par MC
__global__ void hw_zbc_kernel(HWParams p, double* d_price, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.N_paths) return;
    curandState st; init_curand(&st, seed, idx);
    double dt = 10.0 / p.N_steps;
    double r = p.r0;
    double integral = 0.0;
    // on avance jusqu'à S1
    int nS1 = (int)(p.S1 / dt);
    for (int n = 0; n < nS1; ++n) {
        double t0 = n * dt, t1 = (n + 1) * dt;
        double G = curand_normal(&st);
        double rn = m_HW(p, r, t0, t1) + sigma_HW(p, t0, t1) * G;
        integral += 0.5 * (r + rn) * dt;
        r = rn;
    }
    // Prix zéro-coupon P(S1,S2) analytique (avec theta constant approx.)
    double B_S1S2 = (1.0 - exp(-p.a * (p.S2 - p.S1))) / p.a;
    double P_S1S2 = exp(-B_S1S2 * r);
    double payoff = dmax(P_S1S2 - p.K, 0.0) * exp(-integral);
    d_price[idx] = payoff;
}

void launch_hw_bond(const HWParams& p, double* d_P, double* d_f, unsigned long seed) {
    int t = 256, b = (p.N_paths + t - 1) / t;
    hw_bond_kernel<<<b, t>>>(p, d_P, d_f, seed);
}
void launch_hw_zbc(const HWParams& p, double* d_price, unsigned long seed) {
    int t = 256, b = (p.N_paths + t - 1) / t;
    hw_zbc_kernel<<<b, t>>>(p, d_price, seed);
}