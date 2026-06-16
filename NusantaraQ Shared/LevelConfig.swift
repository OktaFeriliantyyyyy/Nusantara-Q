import Foundation
struct LevelConfig {
    let levelNumber: Int
    let pulau: String
    let temaBatik: String
    let gridCols: Int
    let gridRows: Int
    let timeLimit: Int

    var totalPieces: Int { gridCols * gridRows }
}

let levels: [LevelConfig] = [
    LevelConfig(levelNumber: 1, pulau: "Jawa",       temaBatik: "Batik Kawung",      gridCols: 3, gridRows: 3, timeLimit: 60),
    LevelConfig(levelNumber: 2, pulau: "Sumatra",    temaBatik: "Songket Palembang", gridCols: 3, gridRows: 4, timeLimit: 55),
    LevelConfig(levelNumber: 3, pulau: "Kalimantan", temaBatik: "Motif Dayak",       gridCols: 4, gridRows: 3, timeLimit: 50),
    LevelConfig(levelNumber: 4, pulau: "Bali",       temaBatik: "Kain Endek",        gridCols: 4, gridRows: 4, timeLimit: 45),
    LevelConfig(levelNumber: 5, pulau: "Papua",      temaBatik: "Motif Cendrawasih", gridCols: 5, gridRows: 4, timeLimit: 50),
]
