# checkerboard (sharp) on the left half, flat (no detail) on the right half
function stepfield()
    m = Matrix{Float64}(undef, 20, 20)
    for j in 1:20, i in 1:20
        m[i, j] = j <= 10 ? (isodd(i + j) ? 0.0 : 1.0) : 0.5
    end
    m
end

# sharp checkerboard with a flat patch in the middle rows/cols 9:12
function patchfield()
    m = Matrix{Float64}(undef, 20, 20)
    for j in 1:20, i in 1:20
        m[i, j] = (9 <= i <= 12 && 9 <= j <= 12) ? 0.5 : (isodd(i + j) ? 0.0 : 1.0)
    end
    m
end

# a smoothly blurred step edge — no sharp discontinuity anywhere
function blurfield()
    m = Matrix{Float64}(undef, 20, 20)
    for j in 1:20, i in 1:20
        m[i, j] = 0.5 + 0.5 * tanh((j - 10.5) / 1.0)
    end
    m
end
