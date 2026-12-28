# Sizing and layout

Read this for canvas sizes, margins, multi-panel grids, twin axes, outside
legends and colorbars.

## Canvas size

With no size in the request, `dm.figsize_for` returns the active preset's
canvas, so the same request gets the same size whoever draws it:

| Preset | Widths |
|---|---|
| `report`, `web`, `minimal`, `dark` | 9 / 12 / 14.5 / 17 cm |
| `scientific` | one panel 9 cm (a column), grids and `dense`/`strip` 17 cm |
| `presentation` | 11.4 / 15.4 / 23.4 × 10.5 cm under a 16:9 slide's title; a grid of two or more rows takes the whole slide, 25.4 × 14.29 cm |
| `poster` | report widths × font size / 8 pt |

Pass what you know and it picks from that table.

| Argument | Effect |
|---|---|
| `n_points=`, `n_series=` | sparse charts get the narrow canvas, dense ones the wide |
| `labels=names` | wide enough for category names to stand flat |
| `dual_axis=True` | room for a second y axis |
| `nrows=`, `ncols=` | a grid of panels: each row a 4:3 cell, or, where that leaves plots under 3 cm once titles, ticks and names are spent (one row of three, or four columns), a 4:3 plot and 1.5 cm for that text per row |
| kind `"barh"`, `"grouped"`, `"matrix"`, `"compact"`, `"dense"`, `"strip"` | horizontal bars, grouped bars, a square heatmap, a small figure, wide time series |
| kind `"slide"`, `"full_slide"` | the body under a 16:9 slide's title (23.4 × 10.5 cm), the whole slide (25.4 × 14.29 cm) |

`presentation` is `scientific` with every point size × 2.6, so a slide chart
is drawn at slide size and its text is readable from the back of the room.

```python
import matplotlib.pyplot as plt
import dartwork_mpl as dm

dm.style.use("report")
quarters, series = ["Q1", "Q2", "Q3", "Q4"], 3
dm.figsize_for(n_points=len(quarters), n_series=series)  # 12 x 9 cm
regions = ["North region", "South region", "East region", "West region", "Central region"]
dm.figsize_for(n_points=len(regions), n_series=1, labels=regions)  # 12 cm, not 9: flat names
dm.figsize_for("barh", n_points=10, n_series=1)  # 14.5 cm, long labels
dm.figsize_for("grouped", n_points=9, n_series=3)  # 12 cm, like "default"
dm.figsize_for(n_points=40, n_series=2, dual_axis=True)  # 14.5 cm
dm.figsize_for("slide")  # 23.4 x 10.5 cm, under a slide title
dm.figsize_for("full_slide")  # 25.4 x 14.29 cm, the whole 16:9 slide
dm.figsize_for(nrows=2, ncols=2)  # 17 x 13 cm
dm.figsize_for(nrows=2, ncols=3)  # 17 x 8.5 cm
dm.figsize_for(nrows=1, ncols=3)  # 17 x 6 cm, a row carries its text alone
dm.figsize_for(nrows=1, ncols=4)  # 17 x 4.5 cm, 3 cm plots
dm.style.use("presentation")
dm.figsize_for(n_points=len(quarters), n_series=series)  # 11.4 x 10.5 cm
dm.figsize_for(nrows=1, ncols=3)  # 23.4 x 10.5 cm, one row under the title
dm.figsize_for(nrows=2, ncols=2)  # 25.4 x 14.29 cm, the whole slide
```

A size the user names goes to `dm.figsize(width, second)`, which returns the
inch tuple for matplotlib's `figsize=`. Width and height are physical; their
units may differ.

```python
import matplotlib.pyplot as plt
import numpy as np
import dartwork_mpl as dm

dm.style.use("scientific")
x = np.linspace(0, 10, 101)

dm.figsize(dm.col1, "golden")    # paper, one column (9 cm)
dm.figsize(dm.col2, 0.45)        # two columns, height = 0.45 x width
dm.figsize("24cm", "12cm")       # exact width and height
dm.figsize("19.2cm", "12.6cm")   # three 6 cm squares x 2 rows, 0.6 cm gaps
```

Aspect tokens (width:height): `tall` 2:3, `portrait` 4:5, `square` 1:1,
`standard` 4:3 (default), `a4` √2:1, `wide` 3:2, `golden` 1.618:1, `slide`
16:9, `cinema` 2:1, `panoramic` 3:1.

Keep a size the user asked for. The `oversize-width` lint above 17 cm is
page-fit advice, not a limit. DPI changes pixel density, never the physical
size. `dm.save_formats(..., bbox_inches="tight")` crops and changes the size;
the default `None` keeps it.

Pixels are not a physical unit, so `"1920px"` is rejected. Pick the DPI and
convert: 1920 × 1080 px at 200 DPI is
`dm.figsize(dm.inch(1920 / 200), dm.inch(1080 / 200))`, saved with
`dm.save_formats(fig, stem, formats=("png",), dpi=200)`.

## Margins: `dm.simple_layout`

It measures tick labels, axis labels, titles, legends and colorbars, then
sets the outer margins so content sits 1 mm from the canvas edge. Call it after
drawing; call it again after a later change. Where text still collides it fits the labels: an axis name that
runs into another panel or past the figure edge wraps at its spaces
(the same name on the same axis of that grid then wraps the same way),
`wspace` / `hspace` nobody set grow until neighbouring panels' text clears
(while each plot keeps two ems, and only when the wider gap does clear it:
titles wider than their plots stand out further as the plots narrow, and
such a gap goes back; a canvas too small for that is left as it is, so give
it more room or shorter titles), and bottom tick labels that collide or sit closer
than half an em (two names that close read as one) wrap at their spaces
(panels sharing x together) or, when they cannot, turn 30, 45 or 90
degrees, and the angle labels of a polar plot (a radar's category names, a
wind rose's directions) that run into its circle are aligned away from it,
each on the far side of its anchor. Nothing is shortened or made smaller. What you set
stays: spacing you set (`gridspec_kw`, `fig.subplots_adjust`) wins, also
when it is too small, and labels you rotate, align or break yourself are
left as they are, so leave them out unless the user asks. Tick
labels that still overlap are reported as `TICK_OVERLAP`, text over another
panel's text as `CROSS_AXES_OVERLAP`. A title wider than the canvas keeps
its plot: it runs past both edges and `dm.check` reports `OVERFLOW`, so
shorten it or break it with `"\n"`. A `fig.suptitle` keeps the
title pad from the panel titles under it, and a `dm.figure_legend` above
the panels sits between the two.

- `margin="3mm"` (or `dm.mm(3)`) sets the buffer on every side; the default is `"1mm"`.
  A `dm.add_note` line sits that buffer from the left and bottom edges,
  with the plot above it, unless you moved it.
  `margin=0` puts the content flush with the canvas edge, for a figure that
  sits inside another document's frame.
- It fits the GridSpec of the first Axes (nested `subgridspec` included).
- It does not lay out SubFigures: put the panels on one GridSpec (nested
  `subgridspec` is fine) instead.

## Equal grid with panel labels

A grid shares its axes unless the panels measure different things:
`sharex=True, sharey=True`, y named on the first column and x on the bottom
row (`references/craft.md`, "Small multiples"). The default canvas is sized
for that; a name on every panel takes the room of the plots, and on a slide
grid `dm.check` reports `SMALL_PANEL`.

```python
fig, axes = plt.subplots(
    2, 2, figsize=dm.figsize_for(nrows=2, ncols=2), sharex=True, sharey=True
)
for i, ax in enumerate(axes.flat):
    ax.plot(x, np.sin(x + i))
for ax in axes[:, 0]:
    ax.set_ylabel("Response")    # one name per row
for ax in axes[-1]:
    ax.set_xlabel("Time (s)")
dm.label_axes(axes)              # a, b, c, d; labels=["(a)", ...] for others
dm.simple_layout(fig)            # widens hspace / wspace where panels' text meets
plt.close(fig)
```

Each letter is set bold at the title size on its plot's left spine, and
its title follows it on the same line, left-aligned: `a  North`. When one
letter and title are wider than their plot, every letter of the figure goes
inside its plot at the top left instead, the titles stay centred, and the
layout says so; `dm.check` reports a letter that then sits on data
(`LETTER_ON_DATA`): shorten the titles or widen the figure. Letters never
widen the gaps. `simple_layout` places them again, so titles set after
`label_axes` are read; a title you placed yourself (`x=`, `ha=`) is left
where it is.
Panels with both a title and an x label need no `hspace` of your own: the
layout parts them. A spacing the user asks for goes in
`gridspec_kw={"hspace": 0.5}` and then wins.

## Ratios, mosaics and nesting

Ratios split the space inside the margins and gaps, not the whole canvas.

```python
fig, (main, side) = plt.subplots(
    1, 2, figsize=dm.figsize("17cm", "7cm"),
    gridspec_kw={"width_ratios": [2, 1], "wspace": 0.35},
)
main.plot(x, np.sin(x))
side.hist(np.sin(x), bins=12, orientation="horizontal")
dm.simple_layout(fig)
plt.close(fig)

fig, axd = plt.subplot_mosaic(
    "AAB;CDB", figsize=dm.figsize("17cm", "standard"),
    gridspec_kw={"hspace": 0.5, "wspace": 0.4},
)
for name, ax in axd.items():
    ax.plot(x, np.cos(x))
    ax.set_title(name)
dm.label_axes([axd[k] for k in "ABCD"])
dm.simple_layout(fig)
plt.close(fig)

fig = plt.figure(figsize=dm.figsize("17cm", "9cm"))
gs = fig.add_gridspec(1, 2, width_ratios=[3, 2], wspace=0.3)
left = fig.add_subplot(gs[0])
inner = gs[1].subgridspec(2, 1, hspace=0.6)
top, bottom = fig.add_subplot(inner[0]), fig.add_subplot(inner[1])
for ax in (left, top, bottom):
    ax.plot(x, np.sin(x))
dm.simple_layout(fig)            # outer margins from the root grid
plt.close(fig)
```

An exact whole-canvas split (top 70 % of the canvas including its labels)
needs `fig.subfigures` with local margins instead of `simple_layout`:
`references/recipes.md`, "Whole-canvas regions".

## Twin axes, legends outside, colorbars

```python
fig, ax1 = plt.subplots(figsize=dm.figsize("13cm", "wide"))
ax2 = ax1.twinx()
ax1.bar(range(6), [3, 4, 6, 5, 4, 2], color="dc.blue3")
ax2.plot(range(6), [12, 15, 21, 19, 14, 9], color="dc.red5", marker="o")
ax1.set(xlabel="Month", ylabel="Rain (mm)")
ax2.set_ylabel("Temperature (°C)")
dm.simple_layout(fig)
plt.close(fig)

fig, ax1 = plt.subplots(figsize=dm.figsize("14.5cm", "wide"))
ax2, ax3 = ax1.twinx(), ax1.twinx()  # a third y axis: twinx twice
ax3.spines["right"].set_position(("outward", 40))  # pt, past ax2's labels
ax1.plot(range(6), [3, 4, 6, 5, 4, 2], color="dc.blue5")
ax2.plot(range(6), [9, 12, 17, 21, 19, 14], color="dc.red5")
ax3.plot(range(6), [0.8e6, 1.4e6, 1.1e6, 2.3e6, 1.9e6, 1.0e6], color="dc.green5")
ax1.set(xlabel="Month", ylabel="Rain (mm)")
ax2.set_ylabel("Temperature (°C)")
ax3.set_ylabel("Visitors")
dm.simple_layout(fig)
plt.close(fig)

fig, ax = plt.subplots(figsize=dm.figsize("13cm", "wide"))
for i in range(3):
    ax.plot(x, np.sin(x + i), label=f"Run {i + 1}")
dm.place_legend(ax, loc="right")  # or "above", "below", "left"
dm.simple_layout(fig)            # makes room for the outside legend
plt.close(fig)

fig, ax = plt.subplots(figsize=dm.figsize("11cm", "square"))
im = ax.imshow(np.outer(np.sin(x), np.cos(x)), cmap="dc.blue_red")
fig.colorbar(im, ax=ax, label="Value")
dm.simple_layout(fig)
plt.close(fig)
```

- One legend for panels that share their series: `dm.figure_legend(fig)`
  (above the panels, under a `fig.suptitle`; `loc="below"` puts it under
  everything), then
  `dm.simple_layout(fig)`; it removes the panel legends it replaces.
- Legend inside, away from the data: `dm.place_legend(ax)`.
  `dm.simple_layout(fig)` places it again at the laid-out size. When
  `dm.check` still reports `LEGEND_ON_DATA`, put it on a side.
- Legend outside one side ("legend above the plot"):
  `dm.place_legend(ax, loc="above")`; the library sets the gap, the rows
  that fit along the plot and the clearance of tick labels, and
  `dm.simple_layout(fig)` keeps a title above it. A fixed spot of your
  own is `ax.legend(loc="upper left")`, which the library leaves alone.
- Eight or more lines: `dm.label_line_ends(ax)` names them at their ends.
- A twin pair: `dm.simple_layout` shows the spine each twin draws its
  scale on (the presets hide the right one); the axis
  colours stay neutral unless you colour a side like its series
  (`ax2.tick_params(axis="y", colors=…)`); one legend for both is `dm.place_legend(ax)`,
  never `ax.legend(h1 + h2, l1 + l2)`; it and `dm.label_bars(ax)` put the
  legend and the bar values on the top twin, so the other twin's data is
  never drawn over them.
- A third y axis is `ax.twinx()` twice with the second twin's spine moved
  out, as above. `mpl_toolkits`' `host_subplot` parasites do not move with
  their host, so `dm.simple_layout` leaves such a figure as it was.
- A twin pair may report `CROSS_AXES_OVERLAP` for its shared x ticks; that
  finding is a false positive for twins.
- Values past the scale (`extend="both"`, on the contour call for a contour
  map and on `fig.colorbar` for anything else) get square ends,
  `cbar = fig.colorbar(cs, ax=ax, extendrect=True)`: matplotlib draws them
  as triangles otherwise (`COLORBAR_TRIANGLE_ENDS`). A square end alone
  reads as a little more scale, so the scale's own last tick there says that
  values go on; for 60 to 80, extended both ways:
  `cbar.set_ticks([60, 70, 80], labels=["≤ 60", "70", "≥ 80"])`.

## Balance the visible figure

- On the saved image, compare the space on either side of the plot and
  what belongs with it. Include the scale, side descriptions and direct
  labels when judging the group. Empty data limits may make a plot with
  fitted axes sit off-centre. Trim limits that only provide spare room,
  or fit the canvas to the group. In a comparison where unequal areas
  encode the data, keep their common scale and balance the group around it.
- A vertical colorbar can leave an empty strip on its outside even after
  layout when its slot is wider than the drawn scale. Reduce `fraction`
  in `fig.colorbar` to fit the slot to the drawn scale, then lay out and
  check again. For an exact width, give the scale a narrow column in the
  plot's GridSpec and pass its Axes as `cax`.
- For an inset or a label in open space, look for a region clear of the
  marks it could cover. Leave room around the whole element, including
  its text and any connectors. Within that region, give it an anchor the
  reader can see, such as the point it explains or the middle of the
  available space. Leave space between the element and the frame or the
  edge of a shaded mark.
- Treat a custom key and its heading as one block. Give the block a shared
  edge or centre with the marks it explains, including when the plot
  reserves extra space for row labels or totals.
