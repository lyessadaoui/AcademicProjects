#include "asian.cuh"

// (a) Simule S, I sur une grille de N pas
__global__ void simulate_SI(AsianParams p, double* d_S, double* d_I, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M) return;
    curandState st; init_curand(&st, seed, idx);
    double dt = p.T / p.N;
    double S = p.x0;
    double I = 0.0;
    d_S[idx * p.N + 0] = S;
    d_I[idx * p.N + 0] = I;
    for (int k = 1; k < p.N; ++k) {
        double G = curand_normal(&st);
        double Sn = S * (1.0 + p.sigma * sqrt(dt) * G);
        double In = ((k - 1) * dt * I + 0.5 * (Sn + S) * dt) / (k * dt);
        S = Sn; I = In;
        d_S[idx * p.N + k] = S;
        d_I[idx * p.N + k] = I;
    }
}

// (b) Monte Carlo imbriqué pour F(t_k, S, I)
__global__ void nested_F(AsianParams p, double* d_S, double* d_I, double* d_F, unsigned long seed) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= p.M * (p.N - 1)) return;
    int traj = idx / (p.N - 1);
    int k = idx % (p.N - 1) + 1;
    double S_k = d_S[traj * p.N + k];
    double I_k = d_I[traj * p.N + k];
    curandState st; init_curand(&st, seed, idx);
    double dt = p.T / p.N;
    int rem = p.N - k;
    double sum = 0.0;
    for (int n = 0; n < p.N_inner; ++n) {
        double S = S_k, I = I_k;
        for (int s = 0; s < rem; ++s) {
            double G = curand_normal(&st);
            double Sn = S * (1.0 + p.sigma * sqrt(dt) * G);
            double In = ((k + s) * dt * I + 0.5 * (Sn + S) * dt) / ((k + s + 1) * dt);
            S = Sn; I = In;
        }
        sum += dmax(S - I, 0.0);
    }
    d_F[traj * (p.N - 1) + (k - 1)] = sum / p.N_inner;
}

void launch_simulate_SI(const AsianParams& p, double* d_S, double* d_I, unsigned long seed) {
    int t = 256, b = (p.M + t - 1) / t;
    simulate_SI<<<b, t>>>(p, d_S, d_I, seed);
}

void launch_nested_F(const AsianParams& p, double* d_S, double* d_I, double* d_F, unsigned long seed) {
    int total = p.M * (p.N - 1);
    int t = 256, b = (total + t - 1) / t;
    nested_F<<<b, t>>>(p, d_S, d_I, d_F, seed);
}