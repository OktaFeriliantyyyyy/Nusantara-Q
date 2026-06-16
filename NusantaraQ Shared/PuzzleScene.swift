import SpriteKit

class PuzzleScene: SKScene {

    var config: LevelConfig!

    var fullImage: UIImage!
    var pieceTextures: [SKTexture] = []

    var pieces: [SKSpriteNode] = []
    var selectedPiece: SKSpriteNode?
    var touchOffset = CGPoint.zero
    var score = 0
    var timeLeft = 0
    var timer: Timer?
    var solvedCount = 0
    var gameOver = false

    var targetPositions: [CGPoint] = []
    var targetNodes: [SKShapeNode] = []
    var ghostNodes: [SKSpriteNode] = []
    var occupiedSlots: [Int: SKSpriteNode] = [:]
    var originalPositions: [Int: CGPoint] = [:]

    var scoreLabel: SKLabelNode!
    var timerLabel: SKLabelNode!

    convenience init(size: CGSize, config: LevelConfig) {
        self.init(size: size)
        self.config = config
    }

    override func didMove(to view: SKView) {
        if config == nil { config = levels[0] }
        timeLeft = config.timeLimit
        backgroundColor = SKColor(red: 0.98, green: 0.95, blue: 0.88, alpha: 1.0)

        // Render batik → UIImage → crop jadi potongan nyata
        let texSize = CGSize(width: 900, height: 900)
        fullImage    = generateBatikImage(for: config, size: texSize)
        pieceTextures = splitTexture(fullImage, cols: config.gridCols, rows: config.gridRows)

        setupUI()
        setupTargetGrid()
        setupPieces()
        startTimer()
    }

    func setupUI() {
        let header = SKShapeNode(rectOf: CGSize(width: frame.width, height: 80))
        header.fillColor = SKColor(red: 0.12, green: 0.08, blue: 0.04, alpha: 1)
        header.strokeColor = .clear
        header.position = CGPoint(x: frame.midX, y: frame.maxY - 40)
        addChild(header)

        let levelLabel = SKLabelNode(text: "\(config.pulau) — \(config.temaBatik)")
        levelLabel.fontName = "Georgia-Bold"
        levelLabel.fontSize = 15
        levelLabel.fontColor = SKColor(red: 1, green: 0.90, blue: 0.65, alpha: 1)
        levelLabel.position = CGPoint(x: frame.midX, y: frame.maxY - 28)
        levelLabel.verticalAlignmentMode = .center
        addChild(levelLabel)

        let levelNum = SKLabelNode(text: "Level \(config.levelNumber)")
        levelNum.fontName = "Georgia"
        levelNum.fontSize = 12
        levelNum.fontColor = SKColor(red: 1, green: 0.80, blue: 0.50, alpha: 0.8)
        levelNum.position = CGPoint(x: frame.midX, y: frame.maxY - 48)
        levelNum.verticalAlignmentMode = .center
        addChild(levelNum)

        scoreLabel = SKLabelNode(text: "Skor: 0")
        scoreLabel.fontName = "Georgia-Bold"
        scoreLabel.fontSize = 14
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: frame.minX + 60, y: frame.maxY - 65)
        scoreLabel.verticalAlignmentMode = .center
        addChild(scoreLabel)

        timerLabel = SKLabelNode(text: "\(timeLeft)s")
        timerLabel.fontName = "Georgia-Bold"
        timerLabel.fontSize = 14
        timerLabel.fontColor = SKColor(red: 1, green: 0.85, blue: 0.30, alpha: 1)
        timerLabel.position = CGPoint(x: frame.maxX - 60, y: frame.maxY - 65)
        timerLabel.verticalAlignmentMode = .center
        addChild(timerLabel)

        let divider = SKShapeNode(rectOf: CGSize(width: frame.width, height: 2))
        divider.fillColor = SKColor(red: 0.55, green: 0.35, blue: 0.15, alpha: 0.5)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: frame.midX, y: dividerY())
        addChild(divider)

        let hint = SKLabelNode(text: "Susun potongan hingga gambar batik terbentuk!")
        hint.fontName = "Georgia"
        hint.fontSize = 11
        hint.fontColor = SKColor(red: 0.5, green: 0.35, blue: 0.20, alpha: 1)
        hint.position = CGPoint(x: frame.midX, y: dividerY() - 14)
        addChild(hint)
    }

    func dividerY() -> CGFloat { frame.midY + 8 }

    func slotSize() -> CGSize {
        let padding: CGFloat = 4
        let areaH = (frame.maxY - 88) - (dividerY() + 28)
        let areaW = frame.width - 20
        let pw = (areaW - padding * CGFloat(config.gridCols - 1)) / CGFloat(config.gridCols)
        let ph = (areaH - padding * CGFloat(config.gridRows - 1)) / CGFloat(config.gridRows)
        let side = min(pw, ph)
        return CGSize(width: side, height: side)
    }

    func setupTargetGrid() {
        let ps = slotSize()
        let pad: CGFloat = 4
        let cellW = ps.width  + pad
        let cellH = ps.height + pad
        let gridW = CGFloat(config.gridCols) * cellW - pad
        let startX = frame.midX - gridW/2 + ps.width/2
        let startY = (frame.maxY - 88) - ps.height/2

        for row in 0..<config.gridRows {
            for col in 0..<config.gridCols {
                let idx = row * config.gridCols + col
                let pos = CGPoint(x: startX + CGFloat(col)*cellW,
                                  y: startY - CGFloat(row)*cellH)
                targetPositions.append(pos)
                let ghost = SKSpriteNode(texture: pieceTextures[idx], size: ps)
                ghost.position = pos
                ghost.alpha    = 0.20
                ghost.zPosition = 0
                addChild(ghost)
                ghostNodes.append(ghost)
                let slot = SKShapeNode(rectOf: ps, cornerRadius: 4)
                slot.strokeColor = SKColor(red: 0.55, green: 0.30, blue: 0.10, alpha: 0.60)
                slot.fillColor   = SKColor(red: 0.88, green: 0.82, blue: 0.72, alpha: 0.25)
                slot.lineWidth   = 1.5
                slot.position    = pos
                slot.zPosition   = 0.5
                addChild(slot)
                targetNodes.append(slot)
            }
        }
    }
    func setupPieces() {
        let ps = slotSize()
        let positions = shuffledPositions()

        for i in 0..<config.totalPieces {
            let piece = SKSpriteNode(texture: pieceTextures[i], size: ps)
            piece.position  = positions[i]
            piece.name      = "piece_\(i)"
            piece.zPosition = 1

            let border = SKShapeNode(rectOf: ps, cornerRadius: 4)
            border.strokeColor = UIColor.white.withAlphaComponent(0.55)
            border.fillColor   = .clear
            border.lineWidth   = 1.5
            border.zPosition   = 2
            piece.addChild(border)

            originalPositions[i] = positions[i]
            pieces.append(piece)
            addChild(piece)
        }
    }

    func shuffledPositions() -> [CGPoint] {
        let ps  = slotSize()
        let pad: CGFloat = 4
        let cellW = ps.width  + pad
        let cellH = ps.height + pad
        let cols  = config.gridCols
        let gridW = CGFloat(cols)*cellW - pad
        let startX = frame.midX - gridW/2 + ps.width/2
        let areaTop    = dividerY() - 28
        let areaBottom = frame.minY + 8
        let areaH      = areaTop - areaBottom
        let rows   = Int(ceil(Double(config.totalPieces)/Double(cols)))
        let startY = areaTop - (areaH - CGFloat(rows)*cellH)/2 - ps.height/2

        var pos: [CGPoint] = []
        for i in 0..<config.totalPieces {
            pos.append(CGPoint(x: startX + CGFloat(i%cols)*cellW,
                               y: startY - CGFloat(i/cols)*cellH))
        }
        return pos.shuffled()
    }
    func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, !self.gameOver else { return }
            self.timeLeft -= 1
            self.timerLabel.text = "\(self.timeLeft)s"
            if self.timeLeft <= 10 {
                self.timerLabel.fontColor = SKColor(red: 1, green: 0.3, blue: 0.2, alpha: 1)
                self.timerLabel.run(SKAction.sequence([
                    SKAction.scale(to: 1.25, duration: 0.1),
                    SKAction.scale(to: 1.0,  duration: 0.1)
                ]))
            }
            if self.timeLeft <= 0 {
                self.timer?.invalidate()
                self.gameOver = true
                self.showResult(win: false)
            }
        }
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)

        for node in nodes(at: loc) {
            if node.name == "btnRestart" {
                timer?.invalidate()
                let s = PuzzleScene(size: size, config: config)
                s.scaleMode = scaleMode
                view?.presentScene(s, transition: .fade(withDuration: 0.4))
                return
            }
            if node.name == "btnNext" {
                timer?.invalidate()
                let next = config.levelNumber
                let s: SKScene = next < levels.count
                    ? PuzzleScene(size: size, config: levels[next])
                    : GameScene(size: size)
                s.scaleMode = scaleMode
                view?.presentScene(s, transition: .fade(withDuration: 0.5))
                return
            }
            if node.name == "btnMenu" {
                timer?.invalidate()
                let s = GameScene(size: size)
                s.scaleMode = scaleMode
                view?.presentScene(s, transition: .fade(withDuration: 0.4))
                return
            }
        }

        guard !gameOver else { return }

        let locked = Set(occupiedSlots.values)
        for piece in pieces.reversed() {
            guard let name = piece.name, name.hasPrefix("piece_") else { continue }
            guard !locked.contains(piece) else { continue }
            if piece.contains(loc) {
                selectedPiece = piece
                touchOffset = CGPoint(x: piece.position.x - loc.x,
                                      y: piece.position.y - loc.y)
                piece.zPosition = 10
                piece.setScale(1.08)
                break
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let piece = selectedPiece else { return }
        let loc = touch.location(in: self)
        piece.position = CGPoint(x: loc.x + touchOffset.x, y: loc.y + touchOffset.y)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let piece = selectedPiece else { return }
        piece.setScale(1.0)
        piece.zPosition = 1
        trySnap(piece: piece)
        selectedPiece = nil
    }

    func trySnap(piece: SKSpriteNode) {
        guard let name = piece.name,
              let idx = Int(name.replacingOccurrences(of: "piece_", with: "")) else { return }

        let snap = min(slotSize().width, slotSize().height) * 0.55
        var bestSlot: Int? = nil
        var bestDist = snap

        for (i, pos) in targetPositions.enumerated() {
            if let occ = occupiedSlots[i], occ != piece { continue }
            let d = hypot(piece.position.x - pos.x, piece.position.y - pos.y)
            if d < bestDist { bestDist = d; bestSlot = i }
        }

        guard let slotIdx = bestSlot else {
            returnToOrigin(piece, idx: idx); return
        }

        if idx == slotIdx {
            snapCorrect(piece: piece, idx: idx, slot: slotIdx)
        } else {
            snapWrong(piece: piece, idx: idx, slot: slotIdx)
        }
    }

    func returnToOrigin(_ piece: SKSpriteNode, idx: Int) {
        if let o = originalPositions[idx] { piece.run(.move(to: o, duration: 0.2)) }
    }

    func snapCorrect(piece: SKSpriteNode, idx: Int, slot: Int) {
        piece.run(.move(to: targetPositions[slot], duration: 0.12))
        piece.zPosition = 2
        occupiedSlots[slot] = piece

        // Ghost hilang → piece asli menutupinya → terlihat menyambung
        ghostNodes[slot].run(.fadeOut(withDuration: 0.18))

        // Hapus border piece agar antar-potongan terlihat menyatu
        piece.children.forEach { $0.run(.fadeOut(withDuration: 0.22)) }

        targetNodes[slot].fillColor   = SKColor(red: 0.25, green: 0.65, blue: 0.25, alpha: 0.20)
        targetNodes[slot].strokeColor = SKColor(red: 0.20, green: 0.60, blue: 0.20, alpha: 0.80)

        solvedCount += 1
        score += 100
        scoreLabel.text = "Skor: \(score)"

        piece.run(.sequence([
            .scale(to: 1.10, duration: 0.07),
            .scale(to: 0.97, duration: 0.07),
            .scale(to: 1.00, duration: 0.06)
        ]))
        starEffect(at: targetPositions[slot])

        if solvedCount == config.totalPieces {
            timer?.invalidate()
            gameOver = true
            score += timeLeft * 10
            scoreLabel.text = "Skor: \(score)"
            revealComplete()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { self.showResult(win: true) }
        }
    }

    func snapWrong(piece: SKSpriteNode, idx: Int, slot: Int) {
        returnToOrigin(piece, idx: idx)
        let s = targetNodes[slot]
        let saved = s.fillColor
        s.run(.sequence([
            .run { s.fillColor = SKColor(red: 0.9, green: 0.15, blue: 0.15, alpha: 0.50) },
            .wait(forDuration: 0.28),
            .run { s.fillColor = saved }
        ]))
        let dx: CGFloat = 7
        piece.run(.sequence([
            .moveBy(x:  dx, y:0, duration:0.04),
            .moveBy(x: -dx*2, y:0, duration:0.04),
            .moveBy(x:  dx*2, y:0, duration:0.04),
            .moveBy(x: -dx, y:0, duration:0.04),
        ]))
        score = max(0, score - 15)
        scoreLabel.text = "Skor: \(score)"
        floatLabel("-15", color: SKColor(red:1,green:0.2,blue:0.2,alpha:1), at: targetPositions[slot])
    }

    func revealComplete() {
        pieces.forEach { p in p.children.forEach { $0.run(.fadeOut(withDuration: 0.4)) } }
        targetNodes.forEach { $0.run(.sequence([.wait(forDuration:0.25), .fadeOut(withDuration:0.4)])) }
        let flash = SKShapeNode(rectOf: frame.size)
        flash.fillColor = .white; flash.strokeColor = .clear
        flash.position = CGPoint(x: frame.midX, y: frame.midY)
        flash.zPosition = 5; flash.alpha = 0
        addChild(flash)
        flash.run(.sequence([
            .fadeAlpha(to: 0.30, duration: 0.15),
            .fadeOut(withDuration: 0.35),
            .removeFromParent()
        ]))
    }

    func starEffect(at pos: CGPoint) {
        let s = SKLabelNode(text: "✦")
        s.fontSize = 24; s.fontColor = SKColor(red:1,green:0.92,blue:0.30,alpha:1)
        s.position = pos; s.zPosition = 15
        addChild(s)
        s.run(.sequence([.group([.moveBy(x:0,y:36,duration:0.45),.fadeOut(withDuration:0.45),.scale(to:1.6,duration:0.45)]),.removeFromParent()]))
    }

    func floatLabel(_ text: String, color: SKColor, at pos: CGPoint) {
        let l = SKLabelNode(text: text)
        l.fontName = "Georgia-Bold"; l.fontSize = 18; l.fontColor = color
        l.position = pos; l.zPosition = 15
        addChild(l)
        l.run(.sequence([.group([.moveBy(x:0,y:26,duration:0.45),.fadeOut(withDuration:0.45)]),.removeFromParent()]))
    }


    func showResult(win: Bool) {
        let ov = SKShapeNode(rectOf: frame.size)
        ov.fillColor = SKColor(red:0,green:0,blue:0,alpha:0.78)
        ov.strokeColor = .clear
        ov.position = CGPoint(x: frame.midX, y: frame.midY)
        ov.zPosition = 20; addChild(ov)

        let title = SKLabelNode(text: win ? "🎉 Batik Tersusun!" : "⏰ Waktu Habis!")
        title.fontName = "Georgia-Bold"; title.fontSize = 28
        title.fontColor = win ? SKColor(red:1,green:0.92,blue:0.30,alpha:1) : .white
        title.position = CGPoint(x: frame.midX, y: frame.midY+100); title.zPosition = 21
        addChild(title)

        let info = SKLabelNode(text: "\(config.temaBatik) · \(config.pulau)")
        info.fontName = "Georgia"; info.fontSize = 14
        info.fontColor = SKColor(red:0.90,green:0.80,blue:0.60,alpha:1)
        info.position = CGPoint(x: frame.midX, y: frame.midY+65); info.zPosition = 21
        addChild(info)

        let sc = SKLabelNode(text: "Skor: \(score)")
        sc.fontName = "Georgia-Bold"; sc.fontSize = 28; sc.fontColor = .white
        sc.position = CGPoint(x: frame.midX, y: frame.midY+25); sc.zPosition = 21
        addChild(sc)

        if win {
            let b = SKLabelNode(text: "+ waktu tersisa \(timeLeft) = \(timeLeft*10)")
            b.fontName = "Georgia"; b.fontSize = 12
            b.fontColor = SKColor(red:0.75,green:1,blue:0.55,alpha:1)
            b.position = CGPoint(x: frame.midX, y: frame.midY-5); b.zPosition = 21
            addChild(b)
        }

        let btnY: CGFloat = frame.midY - (win ? 55 : 42)
        if win && config.levelNumber < levels.count {
            addBtn("Level Berikutnya →", name:"btnNext",  color:SKColor(red:0.18,green:0.52,blue:0.18,alpha:1), at:CGPoint(x:frame.midX,y:btnY))
            addBtn("Ulangi Level",       name:"btnRestart",color:SKColor(red:0.50,green:0.28,blue:0.08,alpha:1), at:CGPoint(x:frame.midX,y:btnY-62))
            addBtn("Menu Utama",         name:"btnMenu",  color:SKColor(red:0.28,green:0.28,blue:0.28,alpha:1), at:CGPoint(x:frame.midX,y:btnY-124))
        } else {
            addBtn(win ? "Main Lagi" : "Coba Lagi", name:"btnRestart", color:SKColor(red:0.58,green:0.16,blue:0.06,alpha:1), at:CGPoint(x:frame.midX,y:btnY))
            addBtn("Menu Utama", name:"btnMenu", color:SKColor(red:0.28,green:0.28,blue:0.28,alpha:1), at:CGPoint(x:frame.midX,y:btnY-62))
        }
    }

    func addBtn(_ text: String, name: String, color: SKColor, at pos: CGPoint) {
        let bg = SKShapeNode(rectOf: CGSize(width:210,height:50), cornerRadius:10)
        bg.fillColor=color; bg.strokeColor = .clear; bg.position=pos; bg.zPosition=21; bg.name=name
        addChild(bg)
        let l = SKLabelNode(text:text)
        l.fontName="Georgia-Bold"; l.fontSize=17; l.fontColor = .white
        l.verticalAlignmentMode = .center; l.position=pos; l.zPosition=22; l.name=name
        addChild(l)
    }
}
