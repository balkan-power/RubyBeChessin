require_relative "board/position"
require_relative "board/move"
require_relative "board/pieces"
require_relative "engine/evaluation"
require_relative "engine/search"
require_relative "engine/uci"

VERSION = "0.3.0"

# Run the engine under UCI

puts "RubyBeChessin #{VERSION}"
puts "(c) 2026 Dimitar Ivanov"
puts """
This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
"""

uci = UCI.new
uci.run unless defined?(Ocran)

# Make sure ocran doesn't get stuck inside the UCI loop