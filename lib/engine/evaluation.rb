PAWN_VALUE = 100
KNIGHT_VALUE = 320
BISHOP_VALUE = 350
ROOK_VALUE = 500
QUEEN_VALUE = 900

def evaluate(position)
  # Calculate and return the score
  eval_score = 0

  # Get evaluation scores from these methods
  eval_score = material_count(position, eval_score)
  eval_score = pawn_evaluation(position, eval_score)
  eval_score = knight_evaluation(position, eval_score)
  
  eval_score /= 100.0
  eval_score
end

# Count amount of material on the board
def material_count(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]

      # Addition for white material, subtraction for black material

      case piece
      # White pieces
      when "P" then eval_score += PAWN_VALUE
      when "N" then eval_score += KNIGHT_VALUE
      when "B" then eval_score += BISHOP_VALUE
      when "R" then eval_score += ROOK_VALUE
      when "Q" then eval_score += QUEEN_VALUE

      # Black pieces
      when "p" then eval_score -= PAWN_VALUE
      when "n" then eval_score -= KNIGHT_VALUE
      when "b" then eval_score -= BISHOP_VALUE
      when "r" then eval_score -= ROOK_VALUE
      when "q" then eval_score -= QUEEN_VALUE
      end

    end
  end
  eval_score
end

# Square values for the pawns
PAWN_PIECE_TABLE = [
   0,  0,  0,  0,  0,  0,  0,  0,
  50, 50, 50, 50, 50, 50, 50, 50,
  10, 10, 20, 30, 30, 20, 10, 10,
   5,  5, 10, 25, 25, 10,  5,  5,
   0,  0,  0, 20, 20,  0,  0,  0,
   5, -5,-20,  0,  0,-20, -5,  5,
   5, 10, 10,-20,-20, 10, 10,  5,
   0,  0,  0,  0,  0,  0,  0,  0
].freeze

# Assess the quality of pawn positioning
def pawn_evaluation(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]
      square = rank * 8 + file

      # Ignore anything that isn't a pawn
      next unless piece == "P" || piece == "p"

      #
      # Center bonus first gives the offset to boost score, then 
      # (file - centre identifier) and make it absolute, then multiply by
      # current rank
      #
      # 3.5 serves to reward d and e files equally. 3 leans d, 4 leans e
      # So if you want to prioritise the a file, you could set it to 0
      # for example, but this is not principled at all. We want to play
      # brilliant moves to make Witty Alien happy!
      #

      # Advance bonus reward for every rank forward a pawn goes.

      # Bonus for pieces heading towards the centre
      # Advance bonus rewards pushing pawns 2 squares instead of 1
      case piece
      when "P"
        advance_bonus = (rank - 1) * 10
        centre_bonus = (9 - (file - 3.5).abs) * (rank + 1)
        eval_score += advance_bonus + centre_bonus + PAWN_PIECE_TABLE[square ^ 56]
        # warn "P-adv bonus#{advance_bonus} cen bonus#{centre_bonus} file#{file} rank#{rank}"
      when "p"
        advance_bonus = (6 - rank) * 10
        centre_bonus = (9 - (file - 3.5).abs) * (8 - rank)
        eval_score -= advance_bonus + centre_bonus + PAWN_PIECE_TABLE[square]
        # warn "p-adv bonus#{advance_bonus} cen bonus#{centre_bonus} file#{file} rank#{rank}"
      end
    end
  end
  eval_score
end

# Square values for the knight
KNIGHT_PIECE_TABLE = [
  -50, -40, -30, -30, -30, -30, -40, -50,
  -40, -20,   0,   0,   0,   0, -20, -40,
  -30,   0,  10,  15,  15,  10,   0, -30,
  -30,   5,  15,  20,  20,  15,   5, -30,
  -30,   0,  15,  20,  20,  15,   0, -30,
  -30,   5,  10,  15,  15,  10,   5, -30,
  -40, -20,   0,   5,   5,   0, -20, -40,
  -50, -40, -30, -30, -30, -30, -40, -50
].freeze

# Assess the quality of knight positioning
def knight_evaluation(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]
      square = rank * 8 + file

      case piece
      when "N"
        eval_score += KNIGHT_PIECE_TABLE[square ^ 56]
      when "n"
        eval_score -= KNIGHT_PIECE_TABLE[square]
      end
    end
  end
  eval_score
end