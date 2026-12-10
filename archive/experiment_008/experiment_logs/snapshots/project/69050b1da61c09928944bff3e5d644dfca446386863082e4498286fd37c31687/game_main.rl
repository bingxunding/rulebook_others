import game

fun main() -> Int:
    let game = play()
    if !(can game.choose_artist(0)):
        return 1
    game.choose_artist(0)
    return 0
