require_relative "board/position"
require_relative "board/move"
require_relative "board/pieces"
require_relative "engine/evaluation"
#require_relative "engine/search" currently unused, W.I.P.
require_relative "engine/make_move"
require_relative "engine/uci"

# --- test output below ---

uci = UCI.new
uci.run unless defined?(Ocran) # make sure ocran doesn't get stuck inside the UCI loop

# puts "Score: #{evaluate(position)}"