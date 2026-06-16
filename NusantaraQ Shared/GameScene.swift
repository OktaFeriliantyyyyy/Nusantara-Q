import SpriteKit

class GameScene: SKScene {

    override func didMove(to view: SKView) {
        setupMenu()
    }

    func setupMenu() {
        backgroundColor = SKColor(red: 0.98, green: 0.95, blue: 0.88, alpha: 1.0)

        
        let title = SKLabelNode(text: "Nusantara Q")
        title.fontName = "Georgia-Bold"
        title.fontSize = 36
        title.fontColor = SKColor(red: 0.5, green: 0.2, blue: 0.1, alpha: 1.0)
        title.position = CGPoint(x: frame.midX, y: frame.midY + 130)
        addChild(title)

        let subtitle = SKLabelNode(text: "Ayo, susun batik daerahmu!")
        subtitle.fontName = "Georgia"
        subtitle.fontSize = 16
        subtitle.fontColor = SKColor(red: 0.4, green: 0.25, blue: 0.1, alpha: 1.0)
        subtitle.position = CGPoint(x: frame.midX, y: frame.midY + 90)
        addChild(subtitle)

        
        for i in 0..<8 {
            let box = SKSpriteNode(color: batikColor(i), size: CGSize(width: 30, height: 30))
            box.position = CGPoint(x: frame.midX - 105 + CGFloat(i * 30), y: frame.midY + 30)
            box.alpha = 0.7
            addChild(box)
        }

      
        let levelInfo = SKLabelNode(text: "5 Pulau  •  5 Level")
        levelInfo.fontName = "Georgia"
        levelInfo.fontSize = 13
        levelInfo.fontColor = SKColor(red: 0.45, green: 0.3, blue: 0.15, alpha: 1.0)
        levelInfo.position = CGPoint(x: frame.midX, y: frame.midY - 10)
        addChild(levelInfo)

      
        let buttonBg = SKShapeNode(rectOf: CGSize(width: 220, height: 54), cornerRadius: 12)
        buttonBg.fillColor = SKColor(red: 0.7, green: 0.2, blue: 0.1, alpha: 1.0)
        buttonBg.strokeColor = .clear
        buttonBg.position = CGPoint(x: frame.midX, y: frame.midY - 65)
        buttonBg.name = "btnMain"
        addChild(buttonBg)

        let buttonLabel = SKLabelNode(text: "Mulai Bermain")
        buttonLabel.fontName = "Georgia-Bold"
        buttonLabel.fontSize = 20
        buttonLabel.fontColor = .white
        buttonLabel.verticalAlignmentMode = .center
        buttonLabel.position = CGPoint(x: frame.midX, y: frame.midY - 65)
        buttonLabel.name = "btnMain"
        addChild(buttonLabel)

       
        let version = SKLabelNode(text: "Jawa · Sumatera · Kalimantan · Bali · Papua")
        version.fontName = "Georgia"
        version.fontSize = 11
        version.fontColor = SKColor(red: 0.5, green: 0.4, blue: 0.3, alpha: 1.0)
        version.position = CGPoint(x: frame.midX, y: frame.midY - 140)
        addChild(version)
    }

    func batikColor(_ index: Int) -> SKColor {
        let colors: [SKColor] = [
            SKColor(red: 0.7, green: 0.2, blue: 0.1, alpha: 1),
            SKColor(red: 0.9, green: 0.7, blue: 0.2, alpha: 1),
            SKColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1),
            SKColor(red: 0.5, green: 0.7, blue: 0.3, alpha: 1),
            SKColor(red: 0.8, green: 0.4, blue: 0.1, alpha: 1),
            SKColor(red: 0.3, green: 0.2, blue: 0.5, alpha: 1),
            SKColor(red: 0.6, green: 0.1, blue: 0.3, alpha: 1),
            SKColor(red: 0.1, green: 0.5, blue: 0.5, alpha: 1),
        ]
        return colors[index % colors.count]
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let tapped = nodes(at: location)
        if tapped.contains(where: { $0.name == "btnMain" }) {
            
            let puzzle = PuzzleScene(size: self.size, config: levels[0])
            puzzle.scaleMode = self.scaleMode
            view?.presentScene(puzzle, transition: SKTransition.fade(withDuration: 0.5))
        }
    }
}
