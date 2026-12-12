require_relative "board/position"
require_relative "board/move"
require_relative "board/pieces"
require_relative "engine/evaluation"
require_relative "engine/search"
require_relative "engine/uci"

VERSION = "0.3.0"

# Run the engine under UCI

puts "RubyBeChessin #{VERSION}"
puts "(c) 2026 Dimitar Ivanov"

uci = UCI.new
uci.run unless defined?(Ocran)

# Make sure ocran doesn't get stuck inside the UCI loop