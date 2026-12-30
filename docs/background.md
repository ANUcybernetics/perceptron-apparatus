# Background

A perceptron with adjustable physical weights is an old idea.
[Frank Rosenblatt's Mark I Perceptron](https://en.wikipedia.org/wiki/Perceptron)
stored its weights in motor-driven potentiometers. Networks have since grown by
many orders of magnitude, but each step a large model takes is still a
multiplication and an addition. This apparatus makes a person do 276 of them.

Other people have taken the "by hand" route with different materials.
[Tom Yeh's AI by Hand series](https://www.bu.edu/csmet/?p=29417) works networks
on paper, and
[Ishan Anand put GPT-2 in a spreadsheet](https://tomshardware.com/tech-industry/artificial-intelligence/chatgpts-ancestor-gpt-2-jammed-into-125gb-excel-sheet-llm-runs-inside-a-spreadsheet-that-you-can-download-from-github).
At the other end, there are
[designs for analog chips that compute attention with charge-based memory cells](https://arxiv.org/abs/2409.19315v1).
We have not found another hand-operated device for a trained network.

The next question is the rest of a transformer block. Attention needs three
operations beyond the ones here. The query-key score multiplies two slider
readings, which a slide rule does as readily as it multiplies by a weight.
Softmax needs an exponential, and a number set as an angle on the log ring is
already read as its exponential. The weighted mix of values is more
multiply-and-add. A four-token, single-head version looks feasible. Nobody has
built one.
