class Position
  attr_accessor :board
  attr_reader :side_to_move, :en_passant_target, :castling_rights
  PROMOTION_PIECES = {
    "q" => :queen,
    "r" => :rook,
    "b" => :bishop,
    "n" => :knight
  }.freeze

  def initialize
    # Define 64 empty squares first
    @board = Array.new(64, ".")

    # Define the back rank
    back_rank = %w[R N B Q K B N R]
    
    # White pieces
    8.times do |file|
      @board[file] = back_rank[file] # White back rank
      @board[8 + file] = "P"
    end

    # Black pieces
    8.times do |file|
      @board[48 + file] = "p"
      @board[56 + file] = back_rank[file].downcase # Black back rank
    end

    @castling_rights = {
      white_kingside: true,
      white_queenside: true,
      black_kingside: true,
      black_queenside: true
    }

    @side_to_move = :white

    @move_history = []
  end

  # Convert chess coordinates into a square index
  def square_to_index(file, rank)
    (rank - 1) * 8 + file
  end

  # Get the piece on a specified square
  def get_piece(file, rank)
    index = square_to_index(file, rank)
    @board[index]
  end

  # Check if a square is occupied
  def square_occupied(index)
    @board[index]
  end

  # Print board output
  def board_output
    # Start at the top of the board (rank 8) and work down to the bottom (rank 1)
    7.downto(0) do |rank|
      # Visit every square from file a to file h in the current row
      8.times do |file|
        # Convert each row and column into a single index so we can access each square in @board
        index = rank * 8 + file
        # Print whatever piece is found on that square index
        print "#{@board[index]} "
      end

      # Output the completed row
      puts
    end
  end

  def valid_move?(move)
    # There must be a piece on the square we're moving from
    piece_symbol = @board[move.from]
    return false if piece_symbol == "."

    # Find the piece object that knows how this piece moves
    color = piece_symbol == piece_symbol.upcase ? :white : :black

    # Enforce the correct side to move turn
    return false unless color == @side_to_move

    piece = case piece_symbol.downcase
      when "p" then Pawn.new(color)
      when "n" then Knight.new(color)
      when "b" then Bishop.new(color)
      when "r" then Rook.new(color)
      when "q" then Queen.new(color)
      when "k" then King.new(color)
      end

    # First, check the piece's movement rules
    return false unless piece.possible_moves(self, move.from).any? do |possible_move|
      possible_move.to == move.to
    end

    # Then, check whether the move leaves our king in check
    is_king_safe?(move, color)
  end

  # All possible legal moves
  def legal_moves
    promotion_rank = @color == :white ? (56..63) : (0..7)

    moves = []

    @board.each_with_index do |piece_symbol, from|
      # Ignore empty squares
      next if piece_symbol == "."

      color = piece_symbol == piece_symbol.upcase ? :white : :black
      next unless color == @side_to_move

      piece = case piece_symbol.downcase
        when "p" then Pawn.new(color)
        when "n" then Knight.new(color)
        when "b" then Bishop.new(color)
        when "r" then Rook.new(color)
        when "q" then Queen.new(color)
        when "k" then King.new(color)
        end

      piece.possible_moves(self, from).each do |move|
        if piece_symbol.downcase == "p" && promotion_rank.include?(move.to)
          # Promote to a knight, bishop, rook, or queen.
          # Handle pawn promoting to a piece
          PROMOTION_PIECES.each_value do |promotion_piece|
            promotion_move = Move.new(move.from, move.to, promotion_piece)
            moves << promotion_move if valid_move?(promotion_move)
          end
        else
          # Otherwise just make a regular move, advancements, captures, etc.
          # Basically, anything that isn't a pawn promotion.
          moves << move if valid_move?(move)
        end
      end
    end

    moves
  end

  def make_move(move)
    moving_piece = @board[move.from]

    @move_history << {
      captured_piece: @board[move.to],
      en_passant_target: @en_passant_target,
      side_to_move: @side_to_move,
      castling_rights: @castling_rights.dup, # Duplicate castling rights so that they can be preserved in move history
      halfmove_clock: @halfmove_clock,
      fullmove_number: @fullmove_number,
      rook_from: nil,
      rook_to: nil
    }

    previous_en_passant_target = @en_passant_target

    piece_name = case moving_piece.downcase
      when "p" then "pawn"
      when "n" then "knight"
      when "b" then "bishop"
      when "r" then "rook"
      when "q" then "queen"
      when "k" then "king"
      end

    # Never change the board if the requested move isn't allowed
    raise "Invalid #{piece_name} move!" unless valid_move?(move)

    # Capture the pawn using the PREVIOUS en passant target
    if moving_piece.downcase == "p" && move.to == previous_en_passant_target && @board[move.to] == "."
      captured_pawn_square = move.to + (@side_to_move == :white ? -8 : 8)
      @move_history.last[:captured_piece] = @board[captured_pawn_square]
      @board[captured_pawn_square] = "."
    end

    # Clear the previous en passant opportunity
    @en_passant_target = nil

    # A pawn moving two squares creates a new en passant target
    if moving_piece.downcase == "p" && (move.to - move.from).abs == 16
      @en_passant_target = (move.from + move.to) / 2
    end

    # Handle castling
    if moving_piece.downcase == "k" &&
      (move.to - move.from).abs == 2

      if move.to > move.from
        # Kingside castling: rook moves one square left
        rook_from = move.from + 3
        rook_to = move.from + 1
      else
        # Queenside castling: rook moves one square right
        rook_from = move.from - 4
        rook_to = move.from - 1
      end

      @board[rook_to] = @board[rook_from]
      @board[rook_from] = "."
    end

    @move_history.last[:rook_from] = rook_from
    @move_history.last[:rook_to] = rook_to

    apply_move!(move)
    switch_turn!
  end

  def undo_move(move)
    previous_state = @move_history.pop
    return unless previous_state

    # Restore the side to move first
    @side_to_move = previous_state[:side_to_move]

    # Restore the moving piece
    moving_piece = @board[move.to]
    @board[move.from] = if move.promote_to
      @side_to_move == :white ? "P" : "p"
    else
      moving_piece
    end

    # Restore captured piece
    @board[move.to] = previous_state[:captured_piece]

    # Restore en passant capture
    if moving_piece.downcase == "p" &&
      move.to == previous_state[:en_passant_target] &&
      previous_state[:captured_piece] != "."
      captured_pawn_square = move.to + (@side_to_move == :white ? -8 : 8)
      @board[captured_pawn_square] = previous_state[:captured_piece]
      @board[move.to] = "."
    end

    # Undo castling rook movement
    if previous_state[:rook_from]
      @board[previous_state[:rook_from]] = @board[previous_state[:rook_to]]
      @board[previous_state[:rook_to]] = "."
    end

    # Restore position metadata
    @en_passant_target = previous_state[:en_passant_target]
    @castling_rights = previous_state[:castling_rights]
    @halfmove_clock = previous_state[:halfmove_clock]
    @fullmove_number = previous_state[:fullmove_number]
  end

  def apply_move!(move)
    # Get the piece from its starting square
    piece = @board[move.from]

    # Remove the piece from its starting square
    @board[move.from] = "."

    # Place the piece on its destination square, check for promotion too
    @board[move.to] = if move.promote_to
      promoted_piece = {
        queen: "Q",
        rook: "R",
        bishop: "B",
        knight: "N"
      }[move.promote_to]

      # Promote to piece, if black then use downcase to set it to lowercase
      @side_to_move == :white ? promoted_piece : promoted_piece.downcase
    else
      piece
    end
  end

  def switch_turn!
    # If side to move is white, switch to black, and vice versa
    @side_to_move = @side_to_move == :white ? :black : :white
  end


  def is_king_safe?(move, color)
    moving_piece = @board[move.from]
    captured_piece = @board[move.to]

    # Temporarily apply the candidate move
    @board[move.from] = "."
    @board[move.to] = moving_piece

    begin
      king_square = @board.index(color == :white ? "K" : "k")

      # Reject positions where the king is missing
      return false unless king_square

      enemy_color = color == :white ? :black : :white
      king = King.new(color)

      !king.square_attacked?(
        self,
        king_square,
        attacking_color: enemy_color
      )
    ensure
      # Always restore the original board
      @board[move.from] = moving_piece
      @board[move.to] = captured_piece
    end
  end

end

class SetBoard
  def self.from_fen(fen, position)
    # The first field of FEN describes the pieces on the board
    piece_placement = fen.split(" ").first

    # FEN lists ranks from rank 8 down to rank 1
    rows = piece_placement.split("/")

    # Start with an empty board before placing pieces
    position.board = Array.new(64, ".")

    rows.each_with_index do |row, row_index|
      # Convert the FEN row number into our board's rank
      rank = 7 - row_index

      # Track which file (column) we are filling
      file = 0

      row.each_char do |character|
        if character.match?(/[1-8]/)
          # A digit means that many consecutive squares are empty
          file += character.to_i
        else
          # A piece letter belongs on the current square
          index = rank * 8 + file
          position.board[index] = character

          # Move to the next file
          file += 1
        end
      end
    end

    # Return the position after loading all the pieces
    position
  end

  def self.to_fen(position)
    # Initialise ranks
    fen_ranks = []

    # Start the count at 0 for empty squares
    7.downto(0) do |rank|
      empty_squares = 0
      rank_string = ""

      # For each file we count every piece in every rank
      8.times do |file|
        piece = position.board[rank * 8 + file]

        # If an empty square is detected, count it up
        if piece == "."
          empty_squares += 1
        else
          # Otherwise don't count and just report the piece back
          rank_string << empty_squares.to_s if empty_squares.positive?
          empty_squares = 0
          rank_string << piece
        end
      end

      # Make FEN position
      rank_string << empty_squares.to_s if empty_squares.positive?
      fen_ranks << rank_string
    end

    piece_placement = fen_ranks.join("/")
    side_to_move = position.side_to_move == :white ? "w" : "b"

    "#{piece_placement} #{side_to_move} KQkq - 0 1"
  end

  def self.start_pos
    # Set the starting FEN notation, init the position and pass both args to from_fen()
    start_fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"

    position = Position.new
    from_fen(start_fen, position)
    position
  end
end