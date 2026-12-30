# Tasks

Each of these tasks ships with trained weights.

## Handwritten digits

MNIST digits are cut down from 28 × 28 pixels to 6 × 6 by keeping every fifth
pixel or so, which gives the 36 inputs. The ten outputs are the digits. The
exported weights score 63.5% on the MNIST test set, against 10% for guessing.
With 64 hidden units the same 6 × 6 images reach 81.5%, so the rest of the gap
to a real digit classifier is the image size.

## Animals

The [UCI Zoo dataset](https://archive.ics.uci.edu/dataset/111/zoo) describes 101
animals by 15 yes-or-no traits (hair, feathers, lays eggs, and so on) and a leg
count. That makes 21 inputs, 15 for the traits and 6 for a one-hot leg count,
and 7 outputs: mammal, bird, reptile, fish, amphibian, insect and invertebrate.
The exported weights get 19 of the 20 held-out animals right, and 100 of the 101
overall; the toad is taken for a mammal. Averaged over repeated cross-validation
the recipe scores 89%.

This is the task to show a visitor. The inputs are things they know about an
animal of their own choosing, and some of the weights can be read. The largest
weight from "feathers" feeds a hidden unit whose strongest output is "bird".

## Next letter

This one is a language model. The alphabet is the nine letters `etaoinshr` and
the space. The network sees the previous three symbols, one-hot (30 inputs), and
scores each of the ten symbols as the next one. Its text is
[_Alice's Adventures in Wonderland_](https://www.gutenberg.org/ebooks/11) and
[_Pride and Prejudice_](https://www.gutenberg.org/ebooks/1342), reduced to the
words that can be spelt with those nine letters.

The exported weights pick the right next symbol 58.8% of the time on held-out
text. A lookup table of every three-symbol context manages 62.2%, so there is
little left to learn at this context length. Feed each prediction back in as the
newest symbol and the apparatus writes `the the the the`, for as long as anyone
is willing to keep going. Choosing among the leading outputs by chance breaks
the loop, at some cost to the spelling.

## Tasks that did not fit

- **Poker hands** shipped with the first build. Its weights turned out to
  predict "nothing in hand" for 9,996 of 10,000 test hands.
- **Dot-matrix digits** (5 × 7 pixels with three flipped) work almost perfectly
  under cross-entropy, but show nothing that MNIST does not.
- **Language identification** from letter frequencies reaches only 54% on
  six-word phrases across ten languages, and 26% on single words.
