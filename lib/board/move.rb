class Move
  attr_reader :from, :to, :promote_to

  def initialize(from, to, promote_to = nil)
    # Store the index of the square the piece leaves
    @from = from

    # Store the index of the square the piece moves to
    @to = to

    # Pawn promotion at backrank to a piece
    @promote_to = promote_to
  end

  # Translate a human-readable square into our board index
  def self.square_to_index(square)
    file = square[0].ord - "a".ord # converts to array index on where "a" file is
    rank = square[1].to_i # converts to integer

    raise ArgumentError, "Invalid square: #{square}" unless square.match?(/\A[a-h][1-8]\z/)

    (rank - 1) * 8 + file
  end

  # Translate a board index back into a square name
  def self.index_to_square(index)
    raise ArgumentError, "Invalid index: #{index}" unless (0...64).cover?(index)

    file = (index % 8 + "a".ord).chr # Extracts the file
    rank = (index / 8) + 1 # Extracts the rank

    "#{file}#{rank}"
  end

  # Read coordinate notation and create a Move
  def self.to_uci(text)
    raise ArgumentError, "Invalid move! #{text} is not a valid move in UCI" unless text.match?(/\A[a-h][1-8][a-h][1-8][qrbn]?\z/)

    # Text is first the square, then how many characters will it apply,
    # so let's say it starts at index 0 or index 2 as shown, then it will ask
    # for 2 characters, occupying index 0 and 1, and then 2 and 3 for the destination.
    from = square_to_index(text[0, 2])
    to = square_to_index(text[2, 2])
    
    # The final index, 4, will only need one character to tell the pawn what it
    # shall promote to. If no promotion, then null value and it shall be left alone
    promote_to = case text[4]
      when "q" then :queen
      when "r" then :rook
      when "b" then :bishop
      when "n" then :knight
      else nil
    end

    Move.new(from, to, promote_to)
  end

  # Convert a move into UCI coordinate notation
  def into_uci_output
    from_suffix = "#{self.class.index_to_square(from)}"
    to_suffix = "#{self.class.index_to_square(to)}"
    # Add promotion to the plethora of moves the engine is capable of making
    promotion_suffix = {
      queen: "q",
      rook: "r",
      bishop: "b",
      knight: "n"
    }[promote_to]
    
    # promotion_suffix fixes bug where pawn goes to back rank without promoting,
    # which is illegal.
    "#{from_suffix}#{to_suffix}#{promotion_suffix}"
  end
end