class Pawn
  attr_reader :color

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    direction = @color == :white ? 8 : -8
    start_rank = @color == :white ? 2 : 7
    moves = []

    # A pawn cannot move beyond the board
    return moves if (@color == :white && (from / 8) == 7) ||
                    (@color == :black && (from / 8) == 0)
    
    # The above code ends up fixing:
    #
    # position startpos moves e2e4 b7b6 f1c4 g8h6 g1f3 a7a6 f3g5 c7c5
    # d1h5 d8c7 g5f7 d7d6 f7h6 g7g6 c4f7 e8d7 h5g4 d7d8 f7e6 d8e8
    # h2h4 f8g7 h4h5 b6b5 h5g6 g7h6 g6h7
    #
    # from crashing the engine like this
    # RubyBeChessin error: NoMethodError: undefined method 'match?' for nil

    # A pawn can move forward if the square is empty
    one_forward = from + direction

    # A pawn can move two squares from its starting attacked_rank,
    # but only if the destination is empty too
    two_forward = from + direction * 2

    left_capture = from + direction - 1
    right_capture = from + direction + 1

    # A pawn can move forward if the square is empty
    if position.board[one_forward] == "."
      moves << Move.new(from, one_forward)

      # Advance 2 squares from the starting rank
      if (from / 8) + 1 == start_rank &&
         position.board[two_forward] == "."
        moves << Move.new(from, two_forward)
      end
    end

    # Capture an enemy piece normally
    if (from % 8).positive? && position.board[left_capture] != "."
    && !friendly_piece?(position.board[left_capture])
      moves << Move.new(from, left_capture)
    end

    if (from % 8) < 7 && position.board[right_capture] != "."
    && !friendly_piece?(position.board[right_capture])
      moves << Move.new(from, right_capture)
    end

    # Capture en passant
    if position.en_passant_target == left_capture && (from % 8).positive?
      moves << Move.new(from, left_capture)
    end

    if position.en_passant_target == right_capture && (from % 8) < 7
      moves << Move.new(from, right_capture)
    end

    moves
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    if @color == :white
      piece.match?(/[A-Z]/)
    else
      piece.match?(/[a-z]/)
    end
  end
end


class Knight
  OFFSETS = [
    [ 1,  2], [ 2,  1],
    [ 2, -1], [ 1, -2],
    [-1, -2], [-2, -1],
    [-2,  1], [-1,  2]
  ].freeze

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    moves = []
    attacked_file = from % 8
    attacked_rank = from / 8

    OFFSETS.each do |file_change, rank_change|
      target_file = attacked_file + file_change
      target_rank = attacked_rank + rank_change

      # A knight can't jump beyond the board's edges
      # Prevent going outside the board into negative indexes
      next unless (0...8).cover?(target_file)
      next unless (0...8).cover?(target_rank)

      to = target_rank * 8 + target_file
      target_piece = position.board[to]

      # Friendly pieces block a landing square; enemies can be captured
      next if friendly_piece?(target_piece)

      moves << Move.new(from, to)
    end

    moves
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    if @color == :white
      piece.match?(/[A-Z]/)
    else
      piece.match?(/[a-z]/)
    end
  end
end

class Bishop
  DIRECTIONS = [
    [ 1,  1], [ 1, -1],
    [-1,  1], [-1, -1]
  ].freeze

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    moves = []
    attacked_file = from % 8
    attacked_rank = from / 8

    DIRECTIONS.each do |file_change, rank_change|
      target_file = attacked_file + file_change
      target_rank = attacked_rank + rank_change

      # Keep travelling diagonally until the board or another piece stops us
      # Prevent going outside the board into negative indexes
      while (0...8).cover?(target_file) && (0...8).cover?(target_rank)

        to = target_rank * 8 + target_file
        target_piece = position.board[to]

        if target_piece == "."
          moves << Move.new(from, to)
        else
          # Captures stop the bishop; friendly pieces cannot be captured
          moves << Move.new(from, to) unless friendly_piece?(target_piece)
          break
        end

        target_file += file_change
        target_rank += rank_change
      end
    end

    moves
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    @color == :white ? piece.match?(/[A-Z]/) : piece.match?(/[a-z]/)
  end
end

class Rook
  DIRECTIONS = [
    [ 1,  0], [-1,  0],
    [ 0,  1], [ 0, -1]
  ].freeze

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    moves = []
    attacked_file = from % 8
    attacked_rank = from / 8

    DIRECTIONS.each do |file_change, rank_change|
      target_file = attacked_file + file_change
      target_rank = attacked_rank + rank_change

      # Follow each attacked_rank or attacked_file until the path is blocked
      # Prevent going outside the board into negative indexes
      while (0...8).cover?(target_file) && (0...8).cover?(target_rank)

        to = target_rank * 8 + target_file
        target_piece = position.board[to]

        if target_piece == "."
          moves << Move.new(from, to)
        else
          moves << Move.new(from, to) unless friendly_piece?(target_piece)
          break
        end

        target_file += file_change
        target_rank += rank_change
      end
    end

    moves
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    @color == :white ? piece.match?(/[A-Z]/) : piece.match?(/[a-z]/)
  end
end

class Queen
  DIRECTIONS = [
    [ 1,  0], [-1,  0],
    [ 0,  1], [ 0, -1],
    [ 1,  1], [ 1, -1],
    [-1,  1], [-1, -1]
  ].freeze

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    moves = []
    attacked_file = from % 8
    attacked_rank = from / 8

    DIRECTIONS.each do |file_change, rank_change|
      target_file = attacked_file + file_change
      target_rank = attacked_rank + rank_change

      # A queen slides in straight lines and diagonals, stopping at blockers
      # Prevent going outside the board into negative indexes
      while (0...8).cover?(target_file) && (0...8).cover?(target_rank)

        to = target_rank * 8 + target_file
        target_piece = position.board[to]

        if target_piece == "."
          moves << Move.new(from, to)
        else
          moves << Move.new(from, to) unless friendly_piece?(target_piece)
          break
        end

        target_file += file_change
        target_rank += rank_change
      end
    end

    moves
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    @color == :white ? piece.match?(/[A-Z]/) : piece.match?(/[a-z]/)
  end
end

class King
  DIRECTIONS = [
    [ 1,  0], [-1,  0],
    [ 0,  1], [ 0, -1],
    [ 1,  1], [ 1, -1],
    [-1,  1], [-1, -1]
  ].freeze

  KNIGHT_OFFSETS = [
    [ 1,  2], [ 1, -2],
    [-1,  2], [-1, -2],
    [ 2,  1], [ 2, -1],
    [-2,  1], [-2, -1]
  ].freeze

  def initialize(color)
    @color = color
  end

  def possible_moves(position, from)
    moves = []
    attacked_file = from % 8
    attacked_rank = from / 8

    DIRECTIONS.each do |file_change, rank_change|
      # A king slides in straight lines and diagonals, one square at a time
      target_file = attacked_file + file_change
      target_rank = attacked_rank + rank_change

      # Prevent going outside the board into negative indexes
      next unless (0...8).cover?(target_file) && (0...8).cover?(target_rank)

      to = target_rank * 8 + target_file
      target_piece = position.board[to]

      if target_piece == "." || !friendly_piece?(target_piece)
        moves << Move.new(from, to)
      end
    end

    # White kingside castling
    if position.castling_rights[:white_kingside] &&
      @color == :white &&
      from == 4 &&
      position.board[7] == "R" &&
      position.board[5] == "." &&
      position.board[6] == "."

      unless square_attacked?(position, 4, attacking_color: :black) ||
            square_attacked?(position, 5, attacking_color: :black) ||
            square_attacked?(position, 6, attacking_color: :black)

        moves << Move.new(4, 6)
      end
    end

    # White queenside castling
    if position.castling_rights[:white_queenside] &&
      @color == :white &&
      from == 4 &&
      position.board[0] == "R" &&
      position.board[1] == "." &&
      position.board[2] == "." &&
      position.board[3] == "."

      unless square_attacked?(position, 2, attacking_color: :black) ||
            square_attacked?(position, 3, attacking_color: :black) ||
            square_attacked?(position, 4, attacking_color: :black)

        moves << Move.new(4, 2)
      end
    end

    # Black kingside castling
    if position.castling_rights[:black_kingside] &&
      @color == :black &&
      from == 60 &&
      position.board[63] == "r" &&
      position.board[62] == "." &&
      position.board[61] == "."

      unless square_attacked?(position, 60, attacking_color: :white) ||
            square_attacked?(position, 61, attacking_color: :white) ||
            square_attacked?(position, 62, attacking_color: :white)

        moves << Move.new(60, 62)
      end
    end

    # Black queenside castling
    if position.castling_rights[:black_queenside] &&
      @color == :black &&
      from == 60 &&
      position.board[56] == "r" &&
      position.board[57] == "." &&
      position.board[58] == "." &&
      position.board[59] == "."

      unless square_attacked?(position, 58, attacking_color: :white) ||
            square_attacked?(position, 59, attacking_color: :white) ||
            square_attacked?(position, 60, attacking_color: :white)

        moves << Move.new(60, 58)
      end
    end
      
    moves
  end

  def square_attacked?(position, target, attacking_color:)
    board = position.board
    attacked_file = target % 8
    attacked_rank = target / 8

    enemy_piece = lambda do |piece|
      next false if piece == "."

      attacking_color == :white ?
        piece.match?(/[A-Z]/) :
        piece.match?(/[a-z]/)
    end

    # Pawn attacks
    # Assumes rank 0 is rank 1 (White's home rank)
    pawn_source_rank = attacked_rank + (attacking_color == :white ? -1 : 1)

    [-1, 1].each do |file_change|
      pawn_file = attacked_file + file_change
      pawn_rank = pawn_source_rank

      next unless (0...8).cover?(pawn_file) && (0...8).cover?(pawn_rank)

      piece = board[pawn_rank * 8 + pawn_file]
      return true if enemy_piece.call(piece) && piece.downcase == "p"
    end

    # Knight attacks
    KNIGHT_OFFSETS.each do |file_change, rank_change|
      knight_file = attacked_file + file_change
      knight_rank = attacked_rank + rank_change

      next unless (0...8).cover?(knight_file) && (0...8).cover?(knight_rank)

      piece = board[knight_rank * 8 + knight_file]
      return true if enemy_piece.call(piece) && piece.downcase == "n"
    end

    # Adjacent enemy king
    DIRECTIONS.each do |file_change, rank_change|
      king_file = attacked_file + file_change
      king_rank = attacked_rank + rank_change

      next unless (0...8).cover?(king_file) && (0...8).cover?(king_rank)

      piece = board[king_rank * 8 + king_file]
      return true if enemy_piece.call(piece) && piece.downcase == "k"
    end

    # Sliding attacks: rook, bishop, and queen
    DIRECTIONS.each do |file_change, rank_change|
      sliding_file = attacked_file + file_change
      sliding_rank = attacked_rank + rank_change
      
      while (0...8).cover?(sliding_file) && (0...8).cover?(sliding_rank)
        piece = board[sliding_rank * 8 + sliding_file]

        if piece != "."
          if enemy_piece.call(piece)
            type = piece.downcase

            # Queen attacks along all 8 directions
            return true if type == "q"

            # Rook attacks horizontally/vertically
            return true if type == "r" && (file_change == 0 || rank_change == 0)

            # Bishop attacks diagonally
            return true if type == "b" && file_change.abs == rank_change.abs
          end

          # Any piece blocks a sliding attack
          break
        end

        sliding_file += file_change
        sliding_rank += rank_change
      end
    end

    false
  end

  private

  def friendly_piece?(piece)
    return false if piece == "."

    @color == :white ? piece.match?(/[A-Z]/) : piece.match?(/[a-z]/)
  end
end