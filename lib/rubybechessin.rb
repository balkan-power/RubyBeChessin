require_relative "board/position"
require_relative "board/make_move"
require_relative "board/pieces"
require_relative "engine/evaluation"

# --- test output below ---
 
position = SetBoard.starting_fen

def find_random_move(position)
  position.legal_moves.sample
end

puts "Score: #{evaluate(position)}"