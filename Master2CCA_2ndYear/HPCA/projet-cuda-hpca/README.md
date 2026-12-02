# Projet CUDA – HPCA

Implémentation des 6 projets CUDA du sujet `projets_HPCA.pdf` (EUMaster4HPC).

## Contenu

| Projet | Dossier | Fichiers principaux |
|--------|---------|---------------------|
| 1. Heston (Euler, exact, presque exact) | `src/` | `heston_euler.cu`, `heston_exact.cu`, `heston_almost_exact.cu` |
| 2. Variance Gamma + réseau de neurones | `src/`, `scripts/` | `variance_gamma.cu`, `generate_vg_dataset.cu`, `train_nn.py` |
| 3. Options asiatiques + régression | `src/` | `asian_nested.cu`, `asian_regression.cu` |
| 4. Merge path + tri par lot | `src/` | `merge_small.cu`, `merge_small_batch.cu`, `sort_small_batch.cu`, `merge_large.cu` |
| 5. PDE bullet (Crank-Nicolson) | `src/` | `pde_bullet.cu` |
| 6. Hull-White + sensibilités | `src/` | `hull_white.cu` |

## Arborescence

```
projet-cuda-hpca/
├── README.md
├── Makefile
├── main.cu
├── rapport_theorique.tex
├── presentation.tex
├── include/
│   ├── common.cuh
│   ├── gamma.cuh
│   ├── heston.cuh
│   ├── variance_gamma.cuh
│   ├── asian.cuh
│   ├── merge_path.cuh
│   ├── pde_bullet.cuh
│   └── hull_white.cuh
├── src/
│   ├── heston_euler.cu
│   ├── heston_exact.cu
│   ├── heston_almost_exact.cu
│   ├── variance_gamma.cu
│   ├── asian_nested.cu
│   ├── asian_regression.cu
│   ├── merge_small.cu
│   ├── merge_small_batch.cu
│   ├── sort_small_batch.cu
│   ├── merge_large.cu
│   ├── pde_bullet.cu
│   └── hull_white.cu
├── scripts/
│   ├── generate_vg_dataset.cu
│   └── train_nn.py
└── data/
    └── .gitkeep
```

## Prérequis

- CUDA Toolkit 11+ (`nvcc`, `curand`)
- Un GPU compatible (architecture `sm_70` ou supérieure, configurable dans le `Makefile`)
- Python 3.8+ avec `torch`, `numpy`, `pandas` (pour `scripts/train_nn.py`)
- Une distribution LaTeX (`pdflatex`) pour compiler le rapport théorique

## Compilation

```bash
make              # compile bin/projet (tous les launchers dans main.cu)
make vgdataset    # compile bin/vgdataset (génération du dataset CSV du projet 2)
```

## Exécution

```bash
./bin/projet
./bin/vgdataset
python scripts/train_nn.py
```

## Notes d'utilisation

- `pdflatex rapport_theorique.tex` produit le PDF des réponses théoriques.
- Le kernel `pde_bullet.cu` fournit le squelette (initialisation + raccord) ; le pas
  de Crank-Nicolson complet peut être complété avec un PCR parallèle
  (réf. [11] Zhang, Cohen, Owens 2010) ou via `cuSPARSE` (`cusparseDgtsv2`).

## Documentation théorique

Voir `rapport_theorique.tex` (compilable avec `pdflatex`).

## Présentation
Voir `presentation.tex` (6 slides, 8–10 min hors questions).

## Auteur

Projet réalisé dans le cadre du module *HPCA (Advanced high performance computing algorithms and programming many core
architectures)* par Lyes SADAOUI