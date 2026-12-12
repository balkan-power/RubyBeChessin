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

# Assess the quality of pawn positioning
def pawn_evaluation(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]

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
        combined_bonus = (advance_bonus + centre_bonus)
        eval_score += combined_bonus
        # warn "P-adv bonus#{advance_bonus} cen bonus#{centre_bonus}"
      when "p"
        advance_bonus = (6 - rank) * 10
        centre_bonus = (9 - (file - 3.5).abs) * (8 - rank)
        combined_bonus = (advance_bonus + centre_bonus)
        eval_score -= combined_bonus
        # warn "p-adv bonus#{advance_bonus} cen bonus#{centre_bonus}"
      end
    end
  end
  eval_score
end

def knight_attack_bonus(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      # shitty knight attacked squares bonus that simply doesnt work

      # Horrible (k)nightmare to just score knight squares attacked bonus
      knight = Knight.new(piece == "N" ? :white : :black)
      from = rank * 8 + file
      attacked_squares = knight.possible_moves(position, from)
      # Bonus for each square attacked by a knight
      @attacked_squares.each do
        case piece
        when "N"
          eval_score += 7
        when "n"
          eval_score -= 7
        end
      end
    end
  end
  eval_score
end