# Design

## The weight scale

The apparatus as built has a linear scale from -5 to 5 on every weight slot, and
that is what the generator and the digital twin draw unless told otherwise.
Trained weights are not spread evenly over a range like that. Most of them are
small, so they crowd into the middle of each slot, where a millimetre of error
in setting a slider is a large share of the weight it holds.

The code also offers a log scale for anyone building a new one:
`--weight-scale log` on the generator, or `weightScale: "log"` in the twin. The
outer end of the slot is zero, and after a short gap the scale runs from 0.02 to
5 with labels at 1, 2 and 5 in each decade. Equal distances are equal ratios, so
a small weight is set as precisely as a large one. Sign is not on the scale. A
negative weight gets a different marker, which the twin draws hollow, so the
whole slot measures magnitude.[^sign]

[^sign]:
    No apparatus has been built with the log scale, and the physical marker for
    a negative weight is not designed. A second bead colour would do it.

The log scale only suits some sliders. A slider that holds a sum must be linear,
because addition is movement along it. A slider that only ever supplies a factor
can be logarithmic, and it then carries the same scale as the slide rule it is
read against.

`scripts/slider_scale_sim.py` measures how much the choice of scale matters. It
sets every weight slider with a random position error and counts how often the
network still gets the right answer. On the 10,000-image MNIST test set:

| Weights and scale                            | No error | 1% of slot | 2% of slot | 5% of slot |
| -------------------------------------------- | -------- | ---------- | ---------- | ---------- |
| the first weights, linear scale              | 45.8%    | 35.4%      | 28.1%      | 21.7%      |
| the current weights, linear scale            | 63.5%    | 58.1%      | 47.1%      | 25.8%      |
| weights trained for the log scale, log scale | 67.4%    | 65.4%      | 61.2%      | 44.6%      |

On a 110 mm slot, 2% is about 2 mm. The first row is the weights the apparatus
was first shown with, which are at the `linear-weight-scale` tag. The second row
is the current weights, trained for the scale the apparatus has. The third was
measured on weights exported with `--weight-scale log`, which are not kept in
the repository.[^logweights]

[^logweights]:
    They are in the history, at commit `66a1121`, when the log scale was briefly
    the only one.

The linear scale loses most of its accuracy because it is fixed at -5 to 5 while
the largest weight in a layer is between 1.0 and 3.5 across the three tasks
here. A linear scale that ended exactly at each layer's largest weight would
score 55.0% at a 2% error with the current weights, but it would have to be
engraved for one particular set of them.

## Training

The training code lives in `PerceptronApparatus.MLP` (Elixir, on Nx and EXLA)
and is mirrored without dependencies in `js/src/training/`. Some choices in it
exist only because the network will be worked by hand:

- **Cross-entropy loss.** The apparatus only needs the largest output to be the
  right one, and cross-entropy trains for that directly. Mean squared error asks
  for exact output values, and scored 19 points lower on MNIST.
- **Non-negative output weights.** With ring D never negative, every output
  slider only moves upwards as products are added, so ring E needs no negative
  half.
- **Weight noise.** Each training step perturbs every weight afresh, the way a
  slider on the chosen scale is misset, so the network learns weights that still
  work when a slider is slightly off. On the linear scale that is an offset of
  the same size on the apparatus for every weight (standard deviation 1% of the
  slot). On the log scale it is a random factor (log standard deviation 0.1).
- **Fitting to the sliders.** A bias-free ReLU network gives the same answers if
  one hidden unit's incoming weights are multiplied by _k_ and its outgoing
  weights divided by _k_. The training code uses that freedom so that each
  hidden slider just reaches the end of its range while it accumulates and the
  largest output just reaches 5. Weights too small to set are zeroed.

`scripts/candidate_tasks.py` compares the recipes. Mean test accuracy at 6
hidden units over five seeds, with the same network at 64 hidden units for
scale:

| Recipe                          | MNIST | Zoo   | Letters | Dot-matrix |
| ------------------------------- | ----- | ----- | ------- | ---------- |
| mean squared error              | 50.5% | 83.4% | 54.4%   | 51.0%      |
| cross-entropy                   | 69.9% | 95.1% | 59.3%   | 99.9%      |
| + non-negative output weights   | 69.5% | 91.7% | 58.9%   | 99.9%      |
| + weight noise for a log scale  | 68.0% | 93.3% | 57.8%   | 99.8%      |
| + weight noise for linear scale | 64.2% | 89.3% | 57.7%   | 98.2%      |
| 64 hidden units, cross-entropy  | 81.5% | 95.8% | 61.8%   | 99.9%      |

The two weight-noise rows are alternatives, and the linear one is what ships. It
costs about five points on MNIST with perfect sliders and earns them back once
the sliders are imperfect. Set on the linear scale with a 2% slider error, the
best MNIST model scores 23.4% with no weight noise, 33.8% with the log scale's
noise and 45.3% with the linear scale's. The letters model goes from 22.1% to
37.6% to 47.2%.

Train and export a task's weights with:

```bash
mix perceptron.export_weights --task mnist --output docs/mnist-weights.json
mix perceptron.export_weights --task zoo --output docs/zoo-weights.json
mix perceptron.export_weights --task letters --output docs/letters-weights.json
```

Each file holds the weight matrices `B` (36 × 6) and `D` (6 × 10), padded with
zeros where a task uses fewer inputs or outputs, and `test_accuracy`, the
accuracy of the weights as written on examples held out of training. For MNIST
those are the last 6,000 training images, on which the weights score 64.5%.
Training assumes the linear weight scale unless given `--weight-scale log`, and
`mix help perceptron.export_weights` lists the other options. After an export,
`uv run scripts/bundle_weights.py` and `uv run scripts/pick_sample_digits.py`
regenerate the twin's bundled weights and its sample digits.
