# checkerboard (sharp) on the left half, flat (no detail) on the right half
function stepfield()
    m = Matrix{Float64}(undef, 20, 20)
    for j in 1:20, i in 1:20
        m[i, j] = j <= 10 ? (isodd(i + j) ? 0.0 : 1.0) : 0.5
    end
    m
end

# sharp checkerboard with a flat patch in the middle rows/cols 8:13
function patchfield()
    m = Matrix{Float64}(undef, 20, 20)
    for j in 1:20, i in 1:20
        m[i, j] = (8 <= i <= 13 && 8 <= j <= 13) ? 0.5 : (isodd(i + j) ? 0.0 : 1.0)
    end
    m
end
