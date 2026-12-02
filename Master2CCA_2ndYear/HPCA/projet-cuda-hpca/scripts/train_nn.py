"""Entraînement du réseau de neurones f(T,K,kappa,theta,sigma) ~ prix MC (projet 2)."""
import glob
import numpy as np
import torch
import torch.nn as nn
import torch.optim as optim
import pandas as pd

# 1. Charger le dataset CSV (généré par scripts/generate_vg_dataset.cu)
files = glob.glob("data/vg_prices_*.csv")
rows = []
for f in files:
    df = pd.read_csv(f)
    # Récupère T et K depuis le nom de fichier
    T = float(f.split("_T")[1].split("_")[0])
    K = float(f.split("_K")[1].split(".")[0])
    df["T"] = T
    df["K"] = K
    rows.append(df)
data = pd.concat(rows, ignore_index=True)

X = data[["T", "K", "kappa", "theta", "sigma"]].values.astype(np.float32)
Y = data["price"].values.astype(np.float32).reshape(-1, 1)

# Normalisation
Xm, Xs = X.mean(0), X.std(0) + 1e-8
Ym, Ys = Y.mean(0), Y.std(0) + 1e-8
Xn = (X - Xm) / Xs
Yn = (Y - Ym) / Ys

Xt = torch.tensor(Xn)
Yt = torch.tensor(Yn)

# 2. MLP
model = nn.Sequential(
    nn.Linear(5, 64), nn.ReLU(),
    nn.Linear(64, 64), nn.ReLU(),
    nn.Linear(64, 64), nn.ReLU(),
    nn.Linear(64, 1),
)

# 3. Entraînement
opt = optim.Adam(model.parameters(), lr=1e-3)
loss_fn = nn.MSELoss()
for epoch in range(200):
    model.train()
    opt.zero_grad()
    pred = model(Xt)
    loss = loss_fn(pred, Yt)
    loss.backward()
    opt.step()
    if epoch % 20 == 0:
        print(f"epoch {epoch}, loss={loss.item():.6f}")

# 4. Étude des propriétés
model.eval()
def f(x): return model(torch.tensor(x, dtype=torch.float32)).detach().numpy()

# Monotonie en T (croissante) : pour K fixe
K_fix, kappa_fix, theta_fix, sigma_fix = 1.0, 0.5, -0.2, 0.2
Ts = np.linspace(0.5, 2.0, 50)
vals_T = np.array([f([[(t - Xm[0])/Xs[0], (K_fix - Xm[1])/Xs[1],
                       (kappa_fix - Xm[2])/Xs[2], (theta_fix - Xm[3])/Xs[3],
                       (sigma_fix - Xm[4])/Xs[4]]])[0,0] for t in Ts])
print("Monotonie en T : d f / d T =", np.diff(vals_T).mean(), " (doit etre > 0)")

# Monotonie en K (décroissante) : pour T fixe
Ks = np.linspace(0.8, 1.2, 50)
vals_K = np.array([f([[(1.0 - Xm[0])/Xs[0], (k - Xm[1])/Xs[1],
                       (kappa_fix - Xm[2])/Xs[2], (theta_fix - Xm[3])/Xs[3],
                       (sigma_fix - Xm[4])/Xs[4]]])[0,0] for k in Ks])
print("Monotonie en K : d f / d K =", np.diff(vals_K).mean(), " (doit etre < 0)")

# Convexité en K : d^2 f / d K^2 > 0
d2 = np.diff(vals_K, 2)
print("Convexite en K : d^2 f / d K^2 > 0 ?", (d2 > 0).mean())

# Sauvegarde
torch.save({"state": model.state_dict(), "Xm": Xm, "Xs": Xs, "Ym": Ym, "Ys": Ys},
           "model_vg.pt")