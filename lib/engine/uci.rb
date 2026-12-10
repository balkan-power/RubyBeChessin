# currently, it is a bit messy, but i will clean it up at some point
class UCI
  def initialize
    @position = SetBoard.start_pos
  end

  def run
    begin
      # Input UCI commands get interpreted and executed here
      while (line = STDIN.gets)
        command = line.strip.split

        case command[0]
        when "uci"
          puts "id name RubyBeChessin"
          puts "id author balkan-power"
          puts "uciok"

        when "isready"
          puts "readyok"

        when "ucinewgame"
          @position = SetBoard.start_pos

        when "position"
          handle_position(command)

        when "go"
          handle_go()

        when "eval"
          current_score = evaluate(@position)
          puts "Current evaluation: #{current_score}"

        when "quit"
          break

        end

        STDOUT.flush
      end
    rescue StandardError => error
      warn "RubyBeChessin error: #{error.class}: #{error.message}"
      warn error.backtrace.join("\n")
    end
  end

  private

  def handle_position(command)
    moves_index = command.index("moves")
    move_list = moves_index ? command[(moves_index + 1)..] : []

    if command[1] == "startpos"
      @position = SetBoard.start_pos

    elsif command[1] == "fen"
      fen_end = moves_index || command.length
      fen = command[2...fen_end].join(" ")

      @position = Position.new
      SetBoard.from_fen(fen, @position)
    end

    move_list.each do |uci_move|
      move = Move.to_uci(uci_move)
      @position.make_move(move)
    end
  end

  def handle_go
    move = MakeMove.play_best_move(@position)
    puts move ? "bestmove #{move.into_uci_output}" : "bestmove 0000"
  end
end
