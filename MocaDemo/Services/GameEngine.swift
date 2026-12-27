import Foundation
enum GameEngine { static func damage(base: Int, level: Int) -> Int { base + level * 3 + Int.random(in: 0...9) } }
