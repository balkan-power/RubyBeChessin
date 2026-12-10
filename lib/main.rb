require_relative "board/position"
require_relative "board/move"
require_relative "board/pieces"
require_relative "engine/evaluation"
require_relative "engine/search"
require_relative "engine/make_move"
require_relative "engine/uci"

# Run the engine under UCI

uci = UCI.new
uci.run unless defined?(Ocran)

# Make sure ocran doesn't get stuck inside the UCI loop