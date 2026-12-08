class MakeMove
  def find_random_move(position)
    position.legal_moves.sample
  end

  def random_move(position)
    move = find_random_move(position)
    return nil unless move

    position.make_move(move)
    move
  end
end