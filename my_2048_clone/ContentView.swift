import SwiftUI

struct ContentView: View {
    @State private var grid: [[Int]] = Array(repeating: Array(repeating: 0, count: 4), count: 4)
    @State private var score = 0
    @State private var gameOver = false
    @State private var gameWon = false
    @State private var showWinAlert = false
    let tileSize: CGFloat = 80
    let spacing: CGFloat = 10
    
    var body: some View {
        ZStack {
            Color(red: 250/255, green: 248/255, blue: 239/255)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    Text("2048")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color(red: 119/255, green: 110/255, blue: 101/255))
                    
                    Spacer()
                    
                    VStack(spacing: 5) {
                        Text("SCORE")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(red: 119/255, green: 110/255, blue: 101/255))
                        Text("\(score)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(red: 119/255, green: 110/255, blue: 101/255))
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color(red: 187/255, green: 173/255, blue: 160/255))
                    .cornerRadius(5)
                }
                .padding(.horizontal)
                
                Button(action: resetGame) {
                    Text("New Game")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 249/255, green: 246/255, blue: 242/255))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color(red: 143/255, green: 122/255, blue: 102/255))
                        .cornerRadius(5)
                }
                
                ZStack {
                    Rectangle()
                        .fill(Color(red: 187/255, green: 173/255, blue: 160/255))
                        .frame(width: tileSize * 4 + spacing * 5, height: tileSize * 4 + spacing * 5)
                        .cornerRadius(8)
                    
                    ForEach(0..<4, id: \.self) { row in
                        ForEach(0..<4, id: \.self) { col in
                            TileView(value: grid[row][col], size: tileSize)
                                .offset(x: CGFloat(col) * (tileSize + spacing) - 1.5 * (tileSize + spacing),
                                        y: CGFloat(row) * (tileSize + spacing) - 1.5 * (tileSize + spacing))
                        }
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 10)
                        .onEnded { value in
                            let horizontal = abs(value.translation.width)
                            let vertical = abs(value.translation.height)
                            
                            if horizontal > vertical {
                                if value.translation.width > 0 {
                                    moveRight()
                                } else {
                                    moveLeft()
                                }
                            } else {
                                if value.translation.height > 0 {
                                    moveDown()
                                } else {
                                    moveUp()
                                }
                            }
                        }
                )
                
                if gameOver {
                    Text("Game Over!")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(red: 119/255, green: 110/255, blue: 101/255))
                }
            }
        }
        .onAppear {
            resetGame()
        }
        .alert("You Win!", isPresented: $showWinAlert) {
            Button("Continue", role: .cancel) { }
            Button("New Game") { resetGame() }
        }
    }
    
    func resetGame() {
        grid = Array(repeating: Array(repeating: 0, count: 4), count: 4)
        score = 0
        gameOver = false
        gameWon = false
        addRandomTile()
        addRandomTile()
    }
    
    func addRandomTile() {
        var emptyCells: [(row: Int, col: Int)] = []
        for row in 0..<4 {
            for col in 0..<4 {
                if grid[row][col] == 0 {
                    emptyCells.append((row: row, col: col))
                }
            }
        }
        
        if !emptyCells.isEmpty {
            let randomCell = emptyCells.randomElement()!
            grid[randomCell.row][randomCell.col] = Bool.random() ? 2 : 4
            checkWin()
        }
    }
    
    func checkWin() {
        guard !gameWon else { return }
        for row in 0..<4 {
            for col in 0..<4 {
                if grid[row][col] == 2048 {
                    gameWon = true
                    showWinAlert = true
                    return
                }
            }
        }
    }
    
    func checkGameOver() -> Bool {
        for row in 0..<4 {
            for col in 0..<4 {
                if grid[row][col] == 0 {
                    return false
                }
                if col < 3 && grid[row][col] == grid[row][col + 1] {
                    return false
                }
                if row < 3 && grid[row][col] == grid[row + 1][col] {
                    return false
                }
            }
        }
        return true
    }
    
    func slideRowLeft(_ row: [Int]) -> [Int] {
        var newRow = row.filter { $0 != 0 }
        var i = 0
        while i < newRow.count - 1 {
            if newRow[i] == newRow[i + 1] {
                newRow[i] *= 2
                score += newRow[i]
                newRow.remove(at: i + 1)
            }
            i += 1
        }
        while newRow.count < 4 {
            newRow.append(0)
        }
        return newRow
    }
    
    func slideRowRight(_ row: [Int]) -> [Int] {
        let reversed = Array(row.reversed())
        let slid = slideRowLeft(reversed)
        return Array(slid.reversed())
    }
    
    func moveLeft() {
        var newGrid = grid
        var moved = false
        
        for row in 0..<4 {
            let newRow = slideRowLeft(grid[row])
            if newRow != grid[row] {
                moved = true
            }
            newGrid[row] = newRow
        }
        
        if moved {
            grid = newGrid
            addRandomTile()
            if checkGameOver() {
                gameOver = true
            }
        }
    }
    
    func moveRight() {
        var newGrid = grid
        var moved = false
        
        for row in 0..<4 {
            let newRow = slideRowRight(grid[row])
            if newRow != grid[row] {
                moved = true
            }
            newGrid[row] = newRow
        }
        
        if moved {
            grid = newGrid
            addRandomTile()
            if checkGameOver() {
                gameOver = true
            }
        }
    }
    
    func moveUp() {
        var newGrid = grid
        var moved = false
        
        for col in 0..<4 {
            var column = [Int]()
            for row in 0..<4 {
                column.append(grid[row][col])
            }
            let newColumn = slideRowLeft(column)
            
            if newColumn != column {
                moved = true
            }
            
            for row in 0..<4 {
                newGrid[row][col] = newColumn[row]
            }
        }
        
        if moved {
            grid = newGrid
            addRandomTile()
            if checkGameOver() {
                gameOver = true
            }
        }
    }
    
    func moveDown() {
        var newGrid = grid
        var moved = false
        
        for col in 0..<4 {
            var column = [Int]()
            for row in 0..<4 {
                column.append(grid[row][col])
            }
            let newColumn = slideRowRight(column)
            
            if newColumn != column {
                moved = true
            }
            
            for row in 0..<4 {
                newGrid[row][col] = newColumn[row]
            }
        }
        
        if moved {
            grid = newGrid
            addRandomTile()
            if checkGameOver() {
                gameOver = true
            }
        }
    }
}

struct TileView: View {
    let value: Int
    let size: CGFloat
    
    var body: some View {
        Text(value == 0 ? "" : "\(value)")
            .font(.system(size: fontSize(for: value), weight: .bold))
            .foregroundColor(fontColor(for: value))
            .frame(width: size, height: size)
            .background(backgroundColor(for: value))
            .cornerRadius(6)
    }
    
    func backgroundColor(for value: Int) -> Color {
        switch value {
        case 0:
            return Color(red: 205/255, green: 193/255, blue: 180/255)
        case 2:
            return Color(red: 238/255, green: 228/255, blue: 218/255)
        case 4:
            return Color(red: 237/255, green: 224/255, blue: 200/255)
        case 8:
            return Color(red: 242/255, green: 177/255, blue: 121/255)
        case 16:
            return Color(red: 245/255, green: 149/255, blue: 99/255)
        case 32:
            return Color(red: 246/255, green: 124/255, blue: 95/255)
        case 64:
            return Color(red: 246/255, green: 94/255, blue: 59/255)
        case 128:
            return Color(red: 237/255, green: 207/255, blue: 114/255)
        case 256:
            return Color(red: 237/255, green: 204/255, blue: 97/255)
        case 512:
            return Color(red: 237/255, green: 200/255, blue: 80/255)
        case 1024:
            return Color(red: 237/255, green: 197/255, blue: 63/255)
        case 2048:
            return Color(red: 237/255, green: 194/255, blue: 46/255)
        default:
            return Color(red: 60/255, green: 58/255, blue: 50/255)
        }
    }
    
    func fontColor(for value: Int) -> Color {
        switch value {
        case 2, 4:
            return Color(red: 119/255, green: 110/255, blue: 101/255)
        default:
            return Color(red: 249/255, green: 246/255, blue: 242/255)
        }
    }
    
    func fontSize(for value: Int) -> CGFloat {
        switch value {
        case 2...99:
            return 28
        case 100...999:
            return 24
        case 1000...9999:
            return 20
        default:
            return 16
        }
    }
}

#Preview {
    ContentView()
}