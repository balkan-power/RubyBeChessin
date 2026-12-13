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

    best_score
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
  depth = 4
  side_to_move = position.side_to_move # init side to move as variable\
  best_moves = []

  if side_to_move == :white
    best_score = -Float::INFINITY
  else
    best_score = Float::INFINITY
  end

  for move in position.legal_moves do

    position.make_move(move)
    score = minimax(position, depth - 1)
    warn "#{move.into_uci_output} scores #{score}"
    
    if side_to_move == :white
      if best_score < score
        # When a move scores better than the current best:
        best_score = score
        best_moves = [move]

      # When a move ties the current best:
      elsif score == best_score
        # Equal score: add this move to the list
        best_moves << move
      end
    elsif side_to_move == :black
      if best_score > score
        # When a move scores better than the current best:
        best_score = score
        best_moves = [move]

      # When a move ties the current best:
      elsif score == best_score
        # Equal score: add this move to the list
        best_moves << move
      end
    end

    best_move = best_moves.sample

    position.undo_move(move)
  end

  best_move
end

def play_best_move(position)
  move = find_best_move(position)

  # If best move can't be found and score remains infinity for some reason,
  # We play a random legal move because whatever position we're playing is
  # already lost, but engine returns bestmove 0000 when asked to play these
  # positions, so just... idfk, js make it fkin work bru JUST PLAY

  return nil unless move

  position.make_move(move)
  move
end