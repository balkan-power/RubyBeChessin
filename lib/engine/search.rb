def minimax(position, depth)
  return evaluate(position) if depth == 0

  if position.side_to_move == :white
    best_score = -Float::INFINITY

    for move in position.legal_moves do
      position.make_move(move)
      score = minimax(position, depth - 1)
      position.undo_move(move)

      best_score = [best_score, score].max
    end

    eval_score
  else
    best_score = Float::INFINITY
    
    for move in position.legal_moves do
      position.make_move(move)
      score = minimax(position, depth - 1)
      position.undo_move(move)

      best_score = [best_score, score].min
    end

    best_score
  end
end

def find_best_move(position)
  depth = 8
  
end

def play_best_move(position)
  move = find_best_move(position)
  return nil unless move

  position.make_move(move)
  move
end