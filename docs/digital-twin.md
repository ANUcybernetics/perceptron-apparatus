# Digital twin

`js/` is a TypeScript package, `perceptron-apparatus`, that draws the apparatus
in the browser and animates it.

```ts
import { PerceptronApparatus } from "perceptron-apparatus";
import {
  ComputationAnimator,
  ZooInputWidget,
  ZOO_CLASS_NAMES,
  zooWeights,
} from "perceptron-apparatus/widgets";

const apparatus = new PerceptronApparatus(container, {
  nInput: 36,
  nHidden: 6,
  nOutput: 10,
});
const input = new ZooInputWidget(controls);
const animator = new ComputationAnimator(apparatus, zooWeights);

const { prediction } = await animator.compute(input.getValues(), {
  mode: "step",
});
console.log(ZOO_CLASS_NAMES[prediction]);
```

In step mode the animator performs every multiplication in order, turning the
log ring and moving the sliders as a person would. Pass `weightScale: "log"`
with the board's dimensions to draw the log weight scale. The package has three
entry points:

- `perceptron-apparatus`: SVG generation and the slider and log ring animation
  API
- `perceptron-apparatus/widgets`: the animator, input widgets for the tasks
  (`MnistInputWidget`, `ZooInputWidget`, `LettersInputWidget`) and their bundled
  weights
- `perceptron-apparatus/training`: `trainMnist()`, the
  [training recipe](design.md#training) with no dependencies
