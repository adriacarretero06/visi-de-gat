import Foundation
import AppKit
import PDFKit
import CoreGraphics
import ImageIO

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sourcePDF = URL(fileURLWithPath: "/Users/adriamunoz/Desktop/revista.pdf")
let outputPDF = root.appendingPathComponent("outputs/revista-ampliada.pdf")
let tempPDF = root.appendingPathComponent("work/pdfs/new-pages.pdf")
let pageDir = root.appendingPathComponent("work/pdfs/revista")

let W: CGFloat = 595.92
let H: CGFloat = 841.92
let blue = CGColor(red: 0.02, green: 0.10, blue: 1.0, alpha: 1)
let black = CGColor(gray: 0.02, alpha: 1)
let gray = CGColor(gray: 0.35, alpha: 1)

func image(_ name: String) -> CGImage? {
    let url = pageDir.appendingPathComponent(name)
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(src, 0, nil)
}

func font(_ name: String, _ size: CGFloat) -> NSFont {
    NSFont(name: name, size: size) ?? NSFont.systemFont(ofSize: size)
}

func text(_ ctx: CGContext, _ value: String, _ rect: CGRect, size: CGFloat, color: CGColor = black, bold: Bool = false, align: NSTextAlignment = .left) {
    ctx.saveGState()
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = align
    paragraph.lineSpacing = 2
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font(bold ? "Arial-BoldMT" : "ArialMT", size),
        .foregroundColor: NSColor(cgColor: color) ?? .black,
        .paragraphStyle: paragraph
    ]
    (value as NSString).draw(in: rect, withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
    ctx.restoreGState()
}

func label(_ ctx: CGContext, _ value: String, _ x: CGFloat, _ y: CGFloat) {
    text(ctx, value.uppercased(), CGRect(x: x, y: y, width: 260, height: 18), size: 8, color: blue)
}

func headline(_ ctx: CGContext, _ value: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ size: CGFloat = 36) {
    text(ctx, value, CGRect(x: x, y: y, width: width, height: 110), size: size, bold: true)
}

func body(_ ctx: CGContext, _ value: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ size: CGFloat = 11) {
    text(ctx, value, CGRect(x: x, y: y, width: width, height: height), size: size)
}

func imageFit(_ ctx: CGContext, _ img: CGImage, _ rect: CGRect) {
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let scale = min(rect.width / iw, rect.height / ih)
    let dw = iw * scale, dh = ih * scale
    let target = CGRect(x: rect.midX - dw / 2, y: rect.midY - dh / 2, width: dw, height: dh)
    ctx.saveGState(); ctx.setFillColor(CGColor(gray: 0.94, alpha: 1)); ctx.fill(rect); ctx.draw(img, in: target); ctx.restoreGState()
}

func imageGrid(_ ctx: CGContext, _ names: [String], _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ cols: Int = 2) {
    let gap: CGFloat = 8
    let rows = Int(ceil(Double(names.count) / Double(cols)))
    let tileW = (width - CGFloat(cols - 1) * gap) / CGFloat(cols)
    let tileH = (height - CGFloat(rows - 1) * gap) / CGFloat(rows)
    for (i, name) in names.enumerated() {
        guard let img = image(name) else { continue }
        let col = i % cols, row = i / cols
        let r = CGRect(x: x + CGFloat(col) * (tileW + gap), y: y + CGFloat(rows - 1 - row) * (tileH + gap), width: tileW, height: tileH)
        imageFit(ctx, img, r)
        ctx.setStrokeColor(black); ctx.setLineWidth(0.5); ctx.stroke(r)
    }
}

let consumer = CGDataConsumer(url: tempPDF as CFURL)!
var media = CGRect(x: 0, y: 0, width: W, height: H)
let pdf = CGContext(consumer: consumer, mediaBox: &media, nil)!

func begin() { pdf.beginPage(mediaBox: &media); pdf.setFillColor(CGColor(gray: 1, alpha: 1)); pdf.fill(media) }
func end(_ page: Int) { text(pdf, String(format: "%02d", page), CGRect(x: 550, y: 18, width: 28, height: 14), size: 8, color: blue, align: .right); pdf.endPage() }

// 13 - ampliació sobre els sentits
begin()
label(pdf, "capítol 5 · els sentits", 42, 790)
headline(pdf, "El món vist\nper un gat", 42, 675, 360, 42)
body(pdf, "Els gats no veuen el món en blanc i negre. La seva retina té dos tipus principals de cons, sensibles sobretot als blaus i als grocs. Els vermells i els taronges poden aparèixer més apagats, però la seva visió està molt ben adaptada al moviment i a la poca llum.", 42, 550, 265, 100)
body(pdf, "També tenen molts bastons, unes cèl·lules especialitzades en captar la llum. El tapetum lucidum, una capa reflectant situada darrere de la retina, els ajuda a aprofitar millor la il·luminació i és responsable del reflex brillant dels seus ulls.", 320, 550, 230, 100)
imageGrid(pdf, ["page-03.png", "page-05.png", "page-06.png", "page-08.png"], 42, 90, 510, 390, 2)
end(13)

// 14 - conducta i comunicació
begin()
label(pdf, "capítol 6 · comunicar-se", 42, 790)
headline(pdf, "Escoltar abans\nd'actuar", 42, 675, 380, 42)
body(pdf, "Un gat comunica constantment, encara que no utilitzi paraules. La posició de les orelles, el moviment de la cua, la tensió del cos i la mida de les pupil·les formen un llenguatge que canvia segons el context.", 42, 560, 245, 100)
body(pdf, "Una cua alçada pot indicar salutació i confiança. Les orelles cap enrere poden avisar de por o incomoditat. El parpelleig lent sol associar-se a calma, però cap gest s'ha d'interpretar de manera aïllada: cal mirar el cos sencer i la situació.", 315, 560, 240, 100)
ctxBox(pdf, CGRect(x: 42, y: 405, width: 510, height: 95), "REGRA D'OR", "No forcis el contacte. Ofereix una opció, deixa espai i permet que sigui el gat qui decideixi si vol apropar-se.")
imageGrid(pdf, ["page-09.png", "page-10.png", "page-11.png", "page-12.png"], 42, 70, 510, 300, 2)
end(14)

// 15 - casa pensada
begin()
label(pdf, "capítol 7 · la casa", 42, 790)
headline(pdf, "Una casa\namb opcions", 42, 680, 350, 42)
body(pdf, "Fer sentir un gat part de la llar no vol dir omplir-la de joguines. Vol dir oferir-li opcions: un lloc alt, un amagatall, una superfície per gratar, una zona de menjar separada i una finestra segura des d'on observar.", 42, 555, 240, 100)
body(pdf, "Quan pot escollir on descansar, jugar o retirar-se, té més control sobre el seu entorn. Aquest control redueix l'estrès i fa que la convivència sigui més fàcil per a tothom.", 315, 555, 240, 100)
let items = [
    ("01", "ALTURA", "Prestatgeries o arbres per observar."),
    ("02", "REFUGI", "Un racó tranquil on no el molestin."),
    ("03", "JOC", "Objectes que permetin perseguir i capturar."),
    ("04", "RASCAR", "Materials i llocs adequats per marcar."),
    ("05", "RUTINA", "Horaris previsibles i canvis graduals."),
    ("06", "SEGURETAT", "Finestres, balcons i cables protegits.")
]
for (i, item) in items.enumerated() {
    let col = i % 2, row = i / 2
    let x = 42 + CGFloat(col) * 265, y = 405 - CGFloat(row) * 92
    pdf.setStrokeColor(blue); pdf.setLineWidth(1); pdf.stroke(CGRect(x: x, y: y, width: 245, height: 70))
    text(pdf, item.0, CGRect(x: x + 12, y: y + 44, width: 30, height: 16), size: 8, color: blue, bold: true)
    text(pdf, item.1, CGRect(x: x + 48, y: y + 42, width: 180, height: 18), size: 11, bold: true)
    body(pdf, item.2, x + 12, y + 12, 215, 26, 9)
}
imageGrid(pdf, ["page-03.png", "page-06.png", "page-08.png", "page-10.png"], 42, 65, 510, 185, 4)
end(15)

// 16 - síntesi final amb més densitat visual
begin()
label(pdf, "guia ràpida", 42, 790)
headline(pdf, "Entendre és\nfer lloc", 42, 680, 350, 42)
body(pdf, "La llar no és només l'espai que compartim. També és la suma de les possibilitats que oferim: poder mirar, amagar-se, descansar, jugar, olorar i tornar a començar. Un gat segur no necessita una casa perfecta; necessita una casa que l'escolti.", 42, 555, 510, 72, 13)
ctxBox(pdf, CGRect(x: 42, y: 430, width: 510, height: 82), "ABANS DE CANVIAR RES", "Observa. Què repeteix? Què evita? On dorm? Què fa quan hi ha soroll? Les seves rutines són una guia millor que qualsevol llista universal.")
imageGrid(pdf, ["page-03.png", "page-05.png", "page-06.png", "page-08.png", "page-09.png", "page-10.png"], 42, 65, 510, 315, 3)
end(16)

func ctxBox(_ ctx: CGContext, _ rect: CGRect, _ title: String, _ value: String) {
    ctx.setStrokeColor(blue); ctx.setLineWidth(1); ctx.stroke(rect)
    text(ctx, title, CGRect(x: rect.minX + 12, y: rect.maxY - 24, width: rect.width - 24, height: 14), size: 8, color: blue, bold: true)
    body(ctx, value, rect.minX + 12, rect.minY + 16, rect.width - 24, rect.height - 38, 10)
}

pdf.closePDF()

guard let original = PDFDocument(url: sourcePDF), let additions = PDFDocument(url: tempPDF) else { fatalError("No se pudo abrir el PDF") }
for i in 0..<additions.pageCount {
    if let page = additions.page(at: i) { original.insert(page, at: original.pageCount) }
}
original.write(to: outputPDF)
print(outputPDF.path)
