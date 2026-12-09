if @side_to_move == :white
  # Favour white

elsif @side_to_move == :black
  # Favour black

end

def nega_max(position, depth)
  return eval_for_current_side() if depth == 0

  max = -Float::INFINITY
  
  # Generate all legal moves here
  moves = position.legal_moves

  moves.each do |move|
    position.make_move(move)

    score = -nega_max(position, depth - 1)

    position.unmake_move(move)

    max = [score, max].max
  end

  max
end

def alpha_beta(alpha, beta, depth_left)
  if depth_left == 0
    return quiesce(alpha, beta)
  end
  bestValue = -infinity
    for all moves
      score = -alpha_beta( -beta, -alpha, depth_left - 1 )
      if score > best_value
        bestValue = score
      end
      if score > alpha
      alpha = score # alpha acts like max in MiniMax
      end
    end
    if score >= beta
      return best_value # fail soft beta-cutoff, existing the loop here is also fine
    end
  end
  best_value
end

def quiesce(alpha, beta)
  static_eval = evaluate()

  # Stand Pat
  best_value = static_eval
  if best_value >= beta
    return best_value
  end
  if best_value > alpha
    alpha = best_value
  end

  until every_capture_has_been_examined do
    make_capture()
    score = -quiesce(-beta, -alpha)
    TakeBackMove();

    if score >= beta
      return score
    end
    if score > best_value
      best_value = score
    end
    if score > alpha
        alpha = score
    end
  end
  best_value
end