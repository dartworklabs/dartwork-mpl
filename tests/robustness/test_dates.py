"""Date spacing and numeric values on a rendered time series."""

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import pytest

import dartwork_mpl as dm

DAYS = np.array(
    ["2024-02-28", "2024-02-29", "2024-03-02"], dtype="datetime64[D]"
)


@pytest.mark.parametrize(
    "dates", [DAYS, pd.DatetimeIndex(DAYS)], ids=["numpy", "pandas"]
)
def test_layout_preserves_leap_day_and_uneven_spacing(dates) -> None:
    dm.style.use("report")
    fig, ax = plt.subplots(figsize=dm.figsize("12cm", "wide"))
    temperatures = pd.Series([-1.25, 0.5, 2.75], index=dates)
    (line,) = ax.plot(dates, temperatures)
    ax.set_ylabel("Temperature (°C)")

    dm.simple_layout(fig)
    fig.canvas.draw()
    x, y = line.get_xydata().T
    np.testing.assert_array_equal(np.diff(x), [1, 2])
    np.testing.assert_array_equal(y, [-1.25, 0.5, 2.75])
