defmodule Mix.Tasks.Perceptron.GenerateTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  @moduletag :svg

  @output_dir "svg/test/generate"

  setup do
    on_exit(fn -> File.rm_rf!(@output_dir) end)
  end

  # The space at the centre and between the rings is the same on any board, so a
  # preset that's too small leaves its slots with no length.
  for preset <- ["xor", "language"] do
    test "the #{preset} preset has room for its slots" do
      file = Path.join(@output_dir, "#{unquote(preset)}.svg")

      capture_io(fn ->
        Mix.Tasks.Perceptron.Generate.run(["--preset", unquote(preset), "--file", file])
      end)

      slots = Regex.scan(~r/class="top slider"[^>]*d="M 0 0 v (-?[\d.]+)"/, File.read!(file))

      assert slots != []
      assert Enum.all?(slots, fn [_, v] -> String.to_float(v) <= -50 end)
    end
  end
end
