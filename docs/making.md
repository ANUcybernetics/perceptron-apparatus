# Making one

A board need not be 36-6-10. The ring layout follows whatever network shape it
is given:

```elixir
board = PerceptronApparatus.create_board!(1200.0, 25, 5, 10)
svg = PerceptronApparatus.Board.render(board)
```

The SVG marks each path with the cut it needs. On the top plate, `top full` is a
full-depth cut, `top slider` a full-depth routed channel, `top etch` a light
v-cut, `top etch heavy` a heavier one and `top etch indices` the engraved
numbers. On the bottom plate, `bottom slider` is a partial-depth channel that
holds the slider bases captive, and `bottom rotating` is the void for the
rotating log ring.

`docs/` has Typst sources for a poster and an instruction sheet. The poster
reads a weights file directly, so it follows the weights when a task is
retrained.
