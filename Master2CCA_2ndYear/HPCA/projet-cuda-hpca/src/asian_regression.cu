#include "asian.cuh"

// Calcule Gamma et V pour chaque k
__global__ void compute_Gamma_V(AsianParams p, double* d_S, double* d_I, double* d_F,
                                double* d_Gamma, double* d_V) {
    int k = blockIdx.x;
    if (k >= p.N - 1) return;
    int tid = threadIdx.x;
    int nt = blockDim.x;
    __shared__ double sG[36], sV[6];
    if (tid < 36) sG[tid] = 0.0;
    if (tid < 6)  sV[tid] = 0.0;
    __syncthreads();
    for (int i = tid; i < p.M; i += nt) {
        double S = d_S[i * p.N + k];
        double I = d_I[i * p.N + k];
        double F = d_F[i * (p.N - 1) + k];
        double psi[6] = {1.0, S, I, S*S, I*I, S*I};
        for (int a = 0; a < 6; ++a) {
            for (int b = 0; b < 6; ++b) atomicAdd(&sG[a*6+b], psi[a]*psi[b]);
            atomicAdd(&sV[a], F * psi[a]);
        }
    }
    __syncthreads();
    if (tid < 36) d_Gamma[k*36 + tid] = sG[tid] / p.M;
    if (tid < 6)  d_V[k*6 + tid]     = sV[tid] / p.M;
}

// Factorisation LDLt parallèle + résolution pour d=6
__global__ void ldlt_solve(double* d_Gamma, double* d_V, double* d_A) {
    int k = blockIdx.x;
    if (k >= gridDim.x) return;
    int tid = threadIdx.x;
    if (tid >= 6) return;
    __shared__ double L[6][6], D[6], A[6];
    for (int i = tid; i < 36; i += 6)
        L[i/6][i%6] = d_Gamma[k*36 + i];
    __syncthreads();
    for (int j = 0; j < 6; ++j) {
        if (tid == j) {
            double s = L[j][j];
            for (int p = 0; p < j; ++p) s -= L[j][p]*L[j][p]*D[p];
            D[j] = s;
        }
        __syncthreads();
        for (int i = j + 1 + tid; i < 6; i += 6) {
            double s = L[i][j];
            for (int p = 0; p < j; ++p) s -= L[i][p]*L[j][p]*D[p];
            L[i][j] = s / D[j];
        }
        __syncthreads();
    }
    // Résolution
    if (tid == 0) {
        double y[6], z[6];
        for (int i = 0; i < 6; ++i) {
            double s = d_V[k*6 + i];
            for (int j = 0; j < i; ++j) s -= L[i][j]*y[j];
            y[i] = s;
        }
        for (int i = 0; i < 6; ++i) z[i] = y[i] / D[i];
        for (int i = 5; i >= 0; --i) {
            double s = z[i];
            for (int j = i + 1; j < 6; ++j) s -= L[j][i]*A[j];
            A[i] = s;
        }
        for (int i = 0; i < 6; ++i) d_A[k*6 + i] = A[i];
    }
}

void launch_compute_Gamma_V(const AsianParams& p, double* d_S, double* d_I, double* d_F,
                            double* d_Gamma, double* d_V) {
    compute_Gamma_V<<<p.N - 1, 256>>>(p, d_S, d_I, d_F, d_Gamma, d_V);
}

void launch_ldlt_solve(int nK, double* d_Gamma, double* d_V, double* d_A) {
    ldlt_solve<<<nK, 8>>>(d_Gamma, d_V, d_A);
}