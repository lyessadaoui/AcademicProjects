#ifndef GAMMA_CUH
#define GAMMA_CUH
#include "common.cuh"

// Marsaglia-Tsang (réf. [8]) : Gamma(alpha, 1)
__device__ double gamma_marsaglia_tsang(double alpha, curandState* st) {
    if (alpha < 1.0) {
        double u = curand_uniform(st);
        double g = gamma_marsaglia_tsang(alpha + 1.0, st);
        return g * pow(u, 1.0 / alpha);
    }
    double d = alpha - 1.0 / 3.0;
    double c = 1.0 / sqrt(9.0 * d);
    while (true) {
        double v = curand_normal(st);
        double w = (1.0 + c * v);
        if (w <= 0.0) continue;
        w = w * w * w;
        double u = curand_uniform(st);
        if (log(u) <= 0.5 * v * v + d - d * w + d * log(w)) return d * w;
    }
}

// Algorithme 6.7 : Johnk (a <= 1)
__device__ double gamma_johnk(double a, curandState* st) {
    if (a >= 1.0) return gamma_marsaglia_tsang(a, st); // fallback
    while (true) {
        double U = curand_uniform(st);
        double V = curand_uniform(st);
        double X = pow(U, 1.0 / a);
        double Y = pow(V, 1.0 / (1.0 - a));
        if (X + Y <= 1.0) {
            double E = -log(curand_uniform(st));
            return X * E / (X + Y);
        }
    }
}

// Algorithme 6.8 : Best (a >= 1)
__device__ double gamma_best(double a, curandState* st) {
    if (a < 1.0) return gamma_marsaglia_tsang(a, st);
    double b = a - 1.0;
    double c = 3.0 * a - 0.75;
    while (true) {
        double U = curand_uniform(st);
        double V = curand_uniform(st);
        double W = U * (1.0 - U);
        double Y = sqrt(c / W) * (U - 0.5);
        double X = b + Y;
        if (X <= 0.0) continue;
        double Z = 64.0 * W * W * W * V * V * V;
        if (log(Z) <= 2.0 * (b * log(X / b) - Y)) return X;
    }
}
#endif