MAX_DEPTH = 10

def minimax(position, depth)
  return evaluate(position) if depth == 0
  return evaluate(position) if depth > MAX_DEPTH

  legal_moves = position.legal_moves

  return evaluate(position) if legal_moves.empty?

  if position.side_to_move == :white
    best_score = -Float::INFINITY

    legal_moves.each do |move|
      position.make_move(move)
      score = minimax(position, depth - 1)
      position.undo_move(move)

      best_score = [best_score, score].max
    end

  else
    best_score = Float::INFINITY

    legal_moves.each do |move|
      position.make_move(move)
      score = minimax(position, depth - 1)
      position.undo_move(move)

      best_score = [best_score, score].min
    end
  end

  best_score
end