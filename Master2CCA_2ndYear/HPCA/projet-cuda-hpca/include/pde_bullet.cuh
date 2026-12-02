#ifndef PDE_BULLET_CUH
#define PDE_BULLET_CUH
#include "common.cuh"

struct PDEParams {
    double K, T, r, sigma;
    int M_steps;
    int P1, P2;
    double B;
    int Nx, Nt;
    double xmin, xmax;
    int Jmax;
};
#endif