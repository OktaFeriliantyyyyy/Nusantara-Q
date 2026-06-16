import SpriteKit
import UIKit
func generateBatikImage(for config: LevelConfig, size: CGSize) -> UIImage {
    switch config.levelNumber {
    case 1: return generateKawungImage(size: size)
    case 2: return generateSongketImage(size: size)
    case 3: return generateDayakImage(size: size)
    case 4: return generateEndekImage(size: size)
    case 5: return generateCendrawasihImage(size: size)
    default: return generateKawungImage(size: size)
    }
}
func splitTexture(_ sourceImage: UIImage, cols: Int, rows: Int) -> [SKTexture] {
    guard let cgSource = sourceImage.cgImage else { return [] }
    let totalW = CGFloat(cgSource.width)
    let totalH = CGFloat(cgSource.height)
    let pw = totalW / CGFloat(cols)
    let ph = totalH / CGFloat(rows)
    var result: [SKTexture] = []
    for row in 0..<rows {
        for col in 0..<cols {
            let rect = CGRect(x: CGFloat(col)*pw, y: CGFloat(row)*ph, width: pw, height: ph)
            if let cropped = cgSource.cropping(to: rect) {
                let ui = UIImage(cgImage: cropped, scale: sourceImage.scale, orientation: sourceImage.imageOrientation)
                result.append(SKTexture(image: ui))
            }
        }
    }
    return result
}
private func makeImage(size: CGSize, draw: (CGContext) -> Void) -> UIImage {
    let renderer = UIGraphicsImageRenderer(size: size)
    return renderer.image { ctx in draw(ctx.cgContext) }
}

// MARK: - 1. Kawung (Jawa)
// Kunci: unit kecil (size/10) → 10×10 sel → setiap potongan 3×3 dapat area berbeda
func generateKawungImage(size: CGSize) -> UIImage {
    return makeImage(size: size) { ctx in
        let W = size.width, H = size.height

        // Gradient background: atas gelap, bawah sedikit lebih terang
        let colors = [UIColor(red:0.08,green:0.04,blue:0.01,alpha:1).cgColor,
                      UIColor(red:0.18,green:0.10,blue:0.03,alpha:1).cgColor]
        let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: colors as CFArray, locations: [0,1])!
        ctx.drawLinearGradient(grad,
            start: CGPoint(x:W/2,y:0), end: CGPoint(x:W/2,y:H), options: [])

        // Unit kecil supaya potongan kelihatan beda
        let unit: CGFloat = W / 10
        let cols = Int(W / unit) + 2
        let rows = Int(H / unit) + 2

        for row in -1..<rows {
            for col in -1..<cols {
                let offset: CGFloat = row % 2 == 0 ? 0 : unit * 0.5
                let cx = CGFloat(col) * unit + offset
                let cy = CGFloat(row) * unit

                // Warna berubah per baris dan kolom → setiap potongan unik
                let hue = (CGFloat(row * cols + col) * 0.07).truncatingRemainder(dividingBy: 1.0)
                let gold = UIColor(hue: 0.10 + hue*0.08,
                                   saturation: 0.75 + (hue*0.25),
                                   brightness: 0.55 + (hue*0.35),
                                   alpha: 0.90)

                let rx: CGFloat = unit * 0.40
                let ry: CGFloat = unit * 0.24
                let offsets: [(CGFloat, CGFloat, CGFloat)] = [
                    (0,  unit*0.30, 0),
                    (0, -unit*0.30, 0),
                    ( unit*0.30, 0, .pi/2),
                    (-unit*0.30, 0, .pi/2),
                ]
                for (ox, oy, angle) in offsets {
                    ctx.saveGState()
                    ctx.translateBy(x: cx+ox, y: cy+oy)
                    ctx.rotate(by: angle)
                    let r = CGRect(x:-rx, y:-ry, width:rx*2, height:ry*2)
                    gold.setFill(); ctx.fillEllipse(in: r)
                    gold.withAlphaComponent(0.4).setStroke()
                    ctx.setLineWidth(1.2); ctx.strokeEllipse(in: r)
                    ctx.restoreGState()
                }
                // Lingkaran tengah — ukuran bervariasi per sel
                let dr: CGFloat = unit * (0.06 + CGFloat((row+col) % 3) * 0.02)
                UIColor(red:1,green:0.95,blue:0.65,alpha:0.95).setFill()
                ctx.fillEllipse(in: CGRect(x:cx-dr,y:cy-dr,width:dr*2,height:dr*2))

                // Garis silang antar motif
                ctx.setLineWidth(0.5)
                gold.withAlphaComponent(0.20).setStroke()
                ctx.move(to: CGPoint(x:cx-unit*0.5,y:cy))
                ctx.addLine(to: CGPoint(x:cx+unit*0.5,y:cy))
                ctx.move(to: CGPoint(x:cx,y:cy-unit*0.5))
                ctx.addLine(to: CGPoint(x:cx,y:cy+unit*0.5))
                ctx.strokePath()
            }
        }

        // Tambah overlay: garis diagonal tipis agar pojok-pojok berbeda
        ctx.setLineWidth(0.4)
        UIColor(red:1,green:0.85,blue:0.40,alpha:0.08).setStroke()
        var d: CGFloat = 0
        while d < W + H {
            ctx.move(to: CGPoint(x:d,y:0)); ctx.addLine(to: CGPoint(x:0,y:d)); d += unit*0.8
        }
        ctx.strokePath()

        // Border tebal di tepi gambar agar piece pinggir kelihatan beda
        ctx.setLineWidth(unit * 0.6)
        UIColor(red:0.05,green:0.02,blue:0.00,alpha:0.55).setStroke()
        ctx.stroke(CGRect(x:0,y:0,width:W,height:H))
    }
}

// MARK: - 2. Songket Palembang (Sumatra)
func generateSongketImage(size: CGSize) -> UIImage {
    return makeImage(size: size) { ctx in
        let W = size.width, H = size.height

        // Gradient background merah → ungu gelap
        let bg = [UIColor(red:0.45,green:0.04,blue:0.04,alpha:1).cgColor,
                  UIColor(red:0.22,green:0.03,blue:0.18,alpha:1).cgColor]
        let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: bg as CFArray, locations: [0,1])!
        ctx.drawLinearGradient(grad, start:.zero, end:CGPoint(x:W,y:H), options:[])

        let unit: CGFloat = W / 9
        let cols = Int(W/unit)+2, rows = Int(H/unit)+2

        for row in -1..<rows {
            for col in -1..<cols {
                let cx = CGFloat(col)*unit + (row%2==0 ? 0 : unit*0.5)
                let cy = CGFloat(row)*unit*0.80

                // Warna emas bervariasi per posisi
                let bright = 0.55 + CGFloat((row+col*2) % 7) * 0.06
                let gold = UIColor(red:0.90, green:bright*0.85, blue:0.15, alpha:0.92)
                let dark = UIColor(red:0.20,green:0.02,blue:0.08,alpha:1)

                let size1 = unit * (0.38 + CGFloat((row+col)%4)*0.02)
                let d = UIBezierPath()
                d.move(to:    CGPoint(x:cx,        y:cy-size1))
                d.addLine(to: CGPoint(x:cx+size1,  y:cy))
                d.addLine(to: CGPoint(x:cx,        y:cy+size1))
                d.addLine(to: CGPoint(x:cx-size1,  y:cy))
                d.close(); gold.setFill(); d.fill()

                let size2 = size1 * 0.55
                let inner = UIBezierPath()
                inner.move(to:    CGPoint(x:cx,       y:cy-size2))
                inner.addLine(to: CGPoint(x:cx+size2, y:cy))
                inner.addLine(to: CGPoint(x:cx,       y:cy+size2))
                inner.addLine(to: CGPoint(x:cx-size2, y:cy))
                inner.close(); dark.setFill(); inner.fill()

                let sr: CGFloat = unit*0.055
                gold.withAlphaComponent(0.95).setFill()
                ctx.fillEllipse(in: CGRect(x:cx-sr,y:cy-sr,width:sr*2,height:sr*2))
            }
        }
        // Garis benang emas horisontal tipis
        ctx.setLineWidth(0.9)
        UIColor(red:1,green:0.88,blue:0.35,alpha:0.28).setStroke()
        var y: CGFloat = 0
        while y < H { ctx.move(to:CGPoint(x:0,y:y)); ctx.addLine(to:CGPoint(x:W,y:y)); y += unit*0.40 }
        ctx.strokePath()

        // Overlay vignette pojok
        let vign = [UIColor.black.withAlphaComponent(0.0).cgColor,
                    UIColor.black.withAlphaComponent(0.45).cgColor]
        if let vg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                               colors: vign as CFArray, locations:[0,1]) {
            ctx.drawRadialGradient(vg,
                startCenter: CGPoint(x:W/2,y:H/2), startRadius:0,
                endCenter:   CGPoint(x:W/2,y:H/2), endRadius:W*0.75, options:[.drawsAfterEndLocation])
        }
    }
}

// MARK: - 3. Motif Dayak (Kalimantan)
func generateDayakImage(size: CGSize) -> UIImage {
    return makeImage(size: size) { ctx in
        let W = size.width, H = size.height
        UIColor(red:0.14,green:0.07,blue:0.02,alpha:1).setFill()
        ctx.fill(CGRect(x:0,y:0,width:W,height:H))

        let band: CGFloat = H / 9   // 9 band → potongan 3×3 dapat 3 band berbeda
        let pal: [UIColor] = [
            UIColor(red:0.85,green:0.28,blue:0.08,alpha:1),
            UIColor(red:0.92,green:0.72,blue:0.15,alpha:1),
            UIColor(red:0.22,green:0.58,blue:0.32,alpha:1),
            UIColor(red:0.72,green:0.18,blue:0.52,alpha:1),
            UIColor(red:0.20,green:0.48,blue:0.72,alpha:1),
        ]
        for b in 0..<9 {
            let yBase = CGFloat(b)*band
            let c = pal[b % pal.count]
            c.withAlphaComponent(0.18).setFill()
            ctx.fill(CGRect(x:0,y:yBase,width:W,height:band))

            // Zigzag dengan amplitudo berbeda per baris
            let amp = band * (0.25 + CGFloat(b%3)*0.15)
            let path = UIBezierPath()
            let step: CGFloat = band * 0.55
            let steps = Int(W/step)+3
            path.move(to: CGPoint(x:-step, y:yBase+band*0.5))
            for i in 0..<steps {
                let x = CGFloat(i)*step
                let yy = i%2==0 ? yBase+band*0.5-amp : yBase+band*0.5+amp
                path.addLine(to: CGPoint(x:x,y:yy))
            }
            c.setStroke(); ctx.setLineWidth(b%3==0 ? 3.5 : 1.8); path.stroke()

            // Segitiga ukuran berbeda per baris
            let triW: CGFloat = band * (0.5 + CGFloat(b%4)*0.1)
            var tx: CGFloat = CGFloat(b%3) * triW * 0.5   // offset beda per baris
            while tx < W+triW {
                let flip = (Int(tx/triW)+b)%2==0
                let tri = UIBezierPath()
                if flip {
                    tri.move(to:    CGPoint(x:tx,       y:yBase+band*0.12))
                    tri.addLine(to: CGPoint(x:tx+triW,  y:yBase+band*0.12))
                    tri.addLine(to: CGPoint(x:tx+triW/2,y:yBase+band*0.88))
                } else {
                    tri.move(to:    CGPoint(x:tx,       y:yBase+band*0.88))
                    tri.addLine(to: CGPoint(x:tx+triW,  y:yBase+band*0.88))
                    tri.addLine(to: CGPoint(x:tx+triW/2,y:yBase+band*0.12))
                }
                tri.close()
                c.withAlphaComponent(0.58).setFill(); tri.fill()
                c.setStroke(); ctx.setLineWidth(0.9); tri.stroke()
                tx += triW
            }
        }
        // Grid vertikal putus-putus
        ctx.setLineWidth(0.8)
        UIColor(red:1,green:0.88,blue:0.55,alpha:0.14).setStroke()
        ctx.setLineDash(phase:0, lengths:[5,7])
        var x: CGFloat = band*0.6
        while x < W { ctx.move(to:CGPoint(x:x,y:0)); ctx.addLine(to:CGPoint(x:x,y:H)); x += band*0.9 }
        ctx.strokePath()
        ctx.setLineDash(phase:0, lengths:[])
    }
}

// MARK: - 4. Kain Endek (Bali)
func generateEndekImage(size: CGSize) -> UIImage {
    return makeImage(size: size) { ctx in
        let W = size.width, H = size.height

        // Gradient biru → hijau tua
        let bg = [UIColor(red:0.04,green:0.10,blue:0.38,alpha:1).cgColor,
                  UIColor(red:0.04,green:0.25,blue:0.22,alpha:1).cgColor]
        let grad = CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),
                              colors:bg as CFArray, locations:[0,1])!
        ctx.drawLinearGradient(grad, start:CGPoint(x:0,y:0), end:CGPoint(x:W,y:H), options:[])

        let unit: CGFloat = W / 8   // 8 × 8 sel di kanvas 900px → potongan 3×3 dapat area beda
        let cols = Int(W/unit)+2, rows = Int(H/unit)+2
        let pal: [UIColor] = [
            UIColor(red:0.95,green:0.75,blue:0.08,alpha:1),
            UIColor(red:0.92,green:0.28,blue:0.12,alpha:1),
            UIColor(red:0.18,green:0.82,blue:0.52,alpha:1),
            UIColor(red:0.95,green:0.52,blue:0.08,alpha:1),
            UIColor(red:0.72,green:0.18,blue:0.82,alpha:1),
        ]
        for row in -1..<rows {
            for col in -1..<cols {
                let cx = CGFloat(col)*unit + (row%2==0 ? 0 : unit*0.5)
                let cy = CGFloat(row)*unit
                let ci = abs((row*3 + col*7)) % pal.count
                let c  = pal[ci]

                // Jumlah kelopak berbeda per baris: 4, 5, 6, 8
                let petalCounts = [4, 5, 6, 8]
                let nPetal = petalCounts[abs(row) % petalCounts.count]
                for p in 0..<nPetal {
                    let angle = CGFloat(p) * (.pi*2) / CGFloat(nPetal)
                    ctx.saveGState()
                    ctx.translateBy(x:cx,y:cy)
                    ctx.rotate(by:angle)
                    let pr = CGRect(x:-unit*0.09, y:unit*0.08, width:unit*0.18, height:unit*0.30)
                    c.withAlphaComponent(0.80).setFill(); ctx.fillEllipse(in:pr)
                    c.setStroke(); ctx.setLineWidth(0.7); ctx.strokeEllipse(in:pr)
                    ctx.restoreGState()
                }
                let cr: CGFloat = unit*0.13
                UIColor.white.withAlphaComponent(0.90).setFill()
                ctx.fillEllipse(in:CGRect(x:cx-cr,y:cy-cr,width:cr*2,height:cr*2))
                let dr: CGFloat = unit*0.055
                c.setFill()
                ctx.fillEllipse(in:CGRect(x:cx-dr,y:cy-dr,width:dr*2,height:dr*2))
            }
        }
        // Garis diagonal berlapis
        for i in 0..<3 {
            ctx.setLineWidth(CGFloat(i+1)*0.4)
            UIColor.white.withAlphaComponent(0.04 + CGFloat(i)*0.03).setStroke()
            var d: CGFloat = CGFloat(i)*unit*0.3 - H
            while d < W+H { ctx.move(to:CGPoint(x:d,y:0)); ctx.addLine(to:CGPoint(x:d+H,y:H)); d += unit*0.6 }
            ctx.strokePath()
        }
    }
}

// MARK: - 5. Motif Cendrawasih (Papua)
func generateCendrawasihImage(size: CGSize) -> UIImage {
    return makeImage(size: size) { ctx in
        let W = size.width, H = size.height

        // Gradient hijau hutan → hitam
        let bg = [UIColor(red:0.04,green:0.20,blue:0.12,alpha:1).cgColor,
                  UIColor(red:0.02,green:0.08,blue:0.04,alpha:1).cgColor]
        let grad = CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),
                              colors:bg as CFArray, locations:[0,1])!
        ctx.drawLinearGradient(grad, start:CGPoint(x:W*0.3,y:0), end:CGPoint(x:W*0.7,y:H), options:[])

        let pal: [UIColor] = [
            UIColor(red:0.95,green:0.72,blue:0.05,alpha:0.90),
            UIColor(red:0.88,green:0.22,blue:0.58,alpha:0.85),
            UIColor(red:0.18,green:0.78,blue:0.82,alpha:0.85),
            UIColor(red:0.95,green:0.42,blue:0.08,alpha:0.90),
            UIColor(red:0.55,green:0.92,blue:0.22,alpha:0.85),
        ]

        // Bulu: jumlah lebih banyak & lebih rapat → tiap potongan dapat bulu unik
        let n = 20
        let spacing = W / CGFloat(n)
        for f in 0..<n {
            let bx = CGFloat(f)*spacing + spacing/2
            let c  = pal[f % pal.count]
            // Tinggi mulai bervariasi per bulu
            let startY = H * (0.85 + CGFloat(f%5)*0.03)
            let endY   = H * (CGFloat(f%7)*0.04)

            ctx.setLineWidth(f%3==0 ? 4 : f%3==1 ? 2.5 : 1.5)
            c.setStroke()
            let path = UIBezierPath()
            path.move(to: CGPoint(x:bx, y:startY))
            let cp1 = CGPoint(x: bx + spacing*(f%2==0 ? 0.9 : -0.9), y: startY*0.60)
            let cp2 = CGPoint(x: bx - spacing*(f%2==0 ? 0.9 : -0.9), y: startY*0.30)
            path.addCurve(to: CGPoint(x:bx, y:endY), controlPoint1:cp1, controlPoint2:cp2)
            path.stroke()

            // Serat bulu (barbul)
            let barbN = 18
            for b in 0..<barbN {
                let t = CGFloat(b)/CGFloat(barbN-1)
                let mx = bx + (t<0.5 ? 1 : -1) * spacing*0.85 * sin(t * .pi)
                let my = startY + (endY - startY)*t
                let bl = spacing * (0.35 + CGFloat(b%4)*0.08)
                let ba = (t<0.5 ? 1.0 : -1.0) * (.pi * 0.32)
                ctx.setLineWidth(0.7)
                c.withAlphaComponent(0.42).setStroke()
                ctx.move(to: CGPoint(x:mx,y:my))
                ctx.addLine(to: CGPoint(x:mx+cos(ba)*bl, y:my+sin(ba)*bl))
                ctx.strokePath()
            }
        }

        // Lingkaran dekorasi tersebar tidak simetris
        let dots: [(CGFloat,CGFloat,CGFloat)] = [
            (0.10,0.08,1.2),(0.35,0.15,0.9),(0.62,0.05,1.4),(0.85,0.20,1.0),
            (0.20,0.38,1.1),(0.50,0.30,1.5),(0.78,0.42,0.8),(0.08,0.55,1.3),
            (0.42,0.62,1.0),(0.70,0.58,1.2),(0.25,0.78,0.9),(0.60,0.82,1.4),
            (0.88,0.70,1.1),(0.15,0.92,0.8),(0.50,0.95,1.3),(0.82,0.90,1.0),
        ]
        for (px,py,sc) in dots {
            let cx=W*px, cy=H*py, r=W*0.022*sc
            let ci = Int(px*10) % pal.count
            pal[ci].withAlphaComponent(0.80).setFill()
            ctx.fillEllipse(in:CGRect(x:cx-r,y:cy-r,width:r*2,height:r*2))
            UIColor.white.withAlphaComponent(0.20).setStroke()
            ctx.setLineWidth(1.2)
            let or=r*1.9; ctx.strokeEllipse(in:CGRect(x:cx-or,y:cy-or,width:or*2,height:or*2))
        }
    }
}
