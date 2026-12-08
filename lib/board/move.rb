class Move
  attr_reader :from, :to

  def initialize(from, to)
    # Store the index of the square the piece leaves
    @from = from

    # Store the index of the square the piece moves to
    @to = to
  end

  # Translate a human-readable square into our board index
  def self.square_to_index(square)
    file = square[0].ord - "a".ord
    rank = square[1].to_i

    raise ArgumentError, "Invalid square: #{square}" unless
      square.match?(/\A[a-h][1-8]\z/)

    (rank - 1) * 8 + file
  end

  # silly function, by the way
  # Translate a board index back into a square name
  def self.index_to_square(index)
    raise ArgumentError, "Invalid index: #{index}" unless (0...64).cover?(index)

    file = (index % 8 + "a".ord).chr # Extracts the file
    rank = (index / 8) + 1 # Extracts the rank

    "#{file}#{rank}"
  end

  # Read coordinate notation and create a Move
  def self.to_uci(text)
    raise ArgumentError, "Invalid move! #{text} is not a valid move in UCI" unless text.match?(/\A[a-h][1-8][a-h][1-8]\z/)

    from = square_to_index(text[0, 2])
    to = square_to_index(text[2, 2])

    Move.new(from, to)
  end

  # Convert a move into UCI coordinate notation
  def into_uci_output
    "#{self.class.index_to_square(from)}#{self.class.index_to_square(to)}"
  end
end