class MakeMove
  def self.find_best_move(position)
    depth = 10
    warn "Starting search at depth: #{depth}"
    minimax(position, depth)
  end

  def self.play_best_move(position)
    move = find_best_move(position)
    return nil unless move

    position.make_move(move)
    move
  end
end