import math

import numpy as np


def image_metrics(actual, expected):
    a, b = (np.asarray(img, dtype=np.float64)[..., :3] for img in (actual, expected))
    if a.shape != b.shape:
        raise ValueError(f"incompatible RGB images {a.shape} and {b.shape}")
    delta = np.abs(a - b)
    mse = float(np.mean(delta ** 2))
    return dict(mse=mse, rmse=math.sqrt(mse), max_error=int(delta.max()),
                psnr_db=10 * math.log10(255**2 / mse) if mse else None,
                perfect=not mse, matching_pixels_pct=100 * float(np.mean((delta == 0).all(-1))),
                within_1_rgb_pct=100 * float(np.mean((delta <= 1).all(-1))),
                mean_abs_error=float(delta.mean()),
                max_relative_error=float(np.max(delta / np.maximum(np.abs(b), 1))))
