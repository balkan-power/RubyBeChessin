require_relative "board/position"
require_relative "board/move"
require_relative "board/pieces"
require_relative "engine/evaluation"

# --- Test 1: Load the starting position ---
 
position = SetBoard.start_pos

position.board_output

puts SetBoard.to_fen(position)

evaluation = Evaluation.new
puts "Score: #{evaluation.evaluate(position)}"