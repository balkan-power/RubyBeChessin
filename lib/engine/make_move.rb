def find_best_move(position)
  depth = 10
  warn "Starting search at depth: #{depth}"
  
end

def play_best_move(position)
  move = find_best_move(position)
  return nil unless move

  position.make_move(move)
  move
end