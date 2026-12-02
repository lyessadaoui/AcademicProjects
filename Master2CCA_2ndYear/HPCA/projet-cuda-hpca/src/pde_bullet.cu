#include "pde_bullet.cuh"

// Initialise u à maturité
__global__ void init_terminal(PDEParams p, double* u) {
    int ix = blockIdx.x * blockDim.x + threadIdx.x;
    int j  = blockIdx.y;
    if (ix >= p.Nx) return;
    double x = p.xmin + ix * (p.xmax - p.xmin) / (p.Nx - 1);
    double S = exp(x);
    double val = (j >= p.P1 && j <= p.P2) ? dmax(S - p.K, 0.0) : 0.0;
    u[ix * (p.Jmax + 1) + j] = val;
}

// Raccord (équation (6)) : met à jour u à la date T_{M-k}
__global__ void apply_discontinuity(PDEParams p, double* u, int k) {
    int ix = blockIdx.x * blockDim.x + threadIdx.x;
    int j  = blockIdx.y;
    if (ix >= p.Nx) return;
    double x = p.xmin + ix * (p.xmax - p.xmin) / (p.Nx - 1);
    double S = exp(x);
    int idx = ix * (p.Jmax + 1) + j;
    int Pk1 = max(p.P1 - k, 0);
    double val;
    if (j == p.P2)                val = (S >= p.B) ? u[ix*(p.Jmax+1)+p.P2] : 0.0;
    else if (j == Pk1 - 1)        val = (S <  p.B) ? u[ix*(p.Jmax+1)+Pk1] : 0.0;
    else if (j >= Pk1 && j <= p.P2 - 1) {
        double a = (S >= p.B) ? u[ix*(p.Jmax+1)+j] : 0.0;
        double b = (S <  p.B) ? u[ix*(p.Jmax+1)+j+1] : 0.0;
        val = a + b;
    } else val = 0.0;
    u[idx] = val;
}

// Un pas de Crank-Nicolson sur [T_k, T_{k+1}], résolution par PCR
__global__ void cn_step(PDEParams p, const double* uold, double* unew) {
    // Squelette : à compléter avec PCR parallèle (voir réf. [11])
    // Implémentation Thomas séquentielle sur CPU dans le driver pour clarté.
}

void launch_pde_bullet(PDEParams p) {
    // Allocation + init + boucle alternée
    // Voir driver main.cu
}