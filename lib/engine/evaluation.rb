PAWN_VALUE = 100
KNIGHT_VALUE = 320
BISHOP_VALUE = 350
ROOK_VALUE = 500
QUEEN_VALUE = 900

def evaluate(position)
  # Calculate and return the score
  eval_score = 0

  # Get scores from these helpers
  eval_score = lazy_eval(position, eval_score)
  eval_score = pawn_advance_bonus(position, eval_score)
  
  eval_score /= 100.0
  eval_score
end

def lazy_eval(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]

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
  position
  eval_score
end

def pawn_advance_bonus(position, eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      piece = position.board[rank * 8 + file]

      # Pawn advance bonus
      case piece
      # White pawn advance
      when "P"
        eval_score += (rank - 1) * 10
      # Black pawn advance
      when "p"
        eval_score -= (6 - rank) * 10
      end

    end
  end
  position
  eval_score
end

def knight_attack_bonus(eval_score)
  7.downto(0) do |rank|
    8.times do |file|
      # shitty knight attacked squares bonus that simply doesnt work

      # # Horrible (k)nightmare to just score knight squares attacked bonus
      # knight = Knight.new(piece == "N" ? :white : :black)
      # from = rank * 8 + file
      # attacked_squares = knight.possible_moves(position, from)
      # # Bonus for each square attacked by a knight
      # @attacked_squares.each do
      #   case piece
      #   when "N"
      #     eval_score += 7
      #   when "n"
      #     eval_score -= 7
      #   end
      # end
    end
  end
end