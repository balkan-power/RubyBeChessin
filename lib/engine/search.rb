# Favour white
def maxi(depth)
  if depth == 0
    return evaluate(position)
  end
  max = -oo
  for all moves
    score = mini(depth - 1)
      if score > max
        max = score;
      end
    end
  end
  max
end

# Favour black
def mini(depth)
  if depth == 0
    return evaluate(position)
  end
  min = +oo
  for all moves
    score = maxi(depth - 1)
      if score < min
        min = score;
      end
    end
  end
  min
end

