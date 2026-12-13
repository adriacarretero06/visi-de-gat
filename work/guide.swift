import Foundation
import AppKit
import CoreGraphics

let out = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("outputs/revista-guia-sustituciones.pdf")
let W: CGFloat = 595.92, H: CGFloat = 841.92
let blue = CGColor(red: 0.02, green: 0.10, blue: 1.0, alpha: 1)
let black = CGColor(gray: 0.02, alpha: 1)
let light = CGColor(gray: 0.94, alpha: 1)

func f(_ size: CGFloat, _ bold: Bool = false) -> NSFont { NSFont(name: bold ? "Arial-BoldMT" : "ArialMT", size: size) ?? NSFont.systemFont(ofSize: size, weight: bold ? .bold : .regular) }
func draw(_ c: CGContext, _ s: String, _ r: CGRect, _ size: CGFloat = 10, _ color: CGColor = black, _ bold: Bool = false) {
    c.saveGState(); NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
    let p = NSMutableParagraphStyle(); p.lineSpacing = 2
    (s as NSString).draw(in: r, withAttributes: [.font:f(size,bold), .foregroundColor:NSColor(cgColor:color) ?? .black, .paragraphStyle:p])
    NSGraphicsContext.restoreGraphicsState(); c.restoreGState()
}
func label(_ c: CGContext, _ s: String, _ y: CGFloat) { draw(c, s.uppercased(), CGRect(x:42,y:y,width:510,height:16), 8, blue) }
func title(_ c: CGContext, _ s: String, _ y: CGFloat) { draw(c, s, CGRect(x:42,y:y,width:510,height:60), 29, black, true) }
func box(_ c: CGContext, _ heading: String, _ copy: String, _ y: CGFloat, _ h: CGFloat = 118) {
    c.setStrokeColor(blue); c.setLineWidth(1); c.stroke(CGRect(x:42,y:y,width:510,height:h))
    draw(c, heading.uppercased(), CGRect(x:56,y:y+h-27,width:480,height:16), 8, blue, true)
    draw(c, copy, CGRect(x:56,y:y+14,width:480,height:h-48), 10)
}
func entry(_ c: CGContext, _ page: String, _ name: String, _ instruction: String, _ copy: String, _ y: CGFloat) {
    draw(c, "PÀGINA \(page)", CGRect(x:42,y:y+160,width:90,height:16), 8, blue, true)
    draw(c, name, CGRect(x:145,y:y+157,width:397,height:22), 15, black, true)
    draw(c, instruction, CGRect(x:145,y:y+113,width:397,height:38), 9, blue, true)
    draw(c, copy, CGRect(x:145,y:y,width:397,height:105), 9)
}

let consumer = CGDataConsumer(url: out as CFURL)!
var media = CGRect(x:0,y:0,width:W,height:H)
let pdf = CGContext(consumer: consumer, mediaBox: &media, nil)!
func pageStart(_ kicker: String, _ heading: String) { pdf.beginPage(mediaBox:&media); pdf.setFillColor(CGColor(gray:1,alpha:1)); pdf.fill(media); label(pdf,kicker,790); title(pdf,heading,720) }
func pageEnd(_ n: Int) { draw(pdf, String(format:"%02d",n), CGRect(x:540,y:18,width:25,height:14), 8, blue); pdf.endPage() }

pageStart("guia d'edició · versió sassy", "Menys columnes.\nMés revista.")
draw(pdf, "La teva revista té bones idees, però algunes pàgines estan fent de sala d'espera. Aquesta guia indica què substituir, on posar-ho i amb quin text omplir els buits.", CGRect(x:42,y:555,width:500,height:75), 14)
box(pdf, "Regla general", "Quan hi hagi tres o quatre microcolumnes amb una frase cadascuna, converteix-les en un bloc de 2 o 3 paràgrafs. La lectura respira més i el disseny deixa de semblar una fitxa tècnica que ha dormit malament.", 410, 95)
box(pdf, "Com utilitzar aquesta guia", "1. Mantén les imatges i els títols que funcionen.  2. Substitueix els textos petits pels blocs proposats.  3. Deixa aire: un bloc gran necessita marge, no més línies amuntegades.", 270, 105)
draw(pdf, "Els textos proposats estan en català perquè la revista també ho està. El to és proper, clar i amb una mica de caràcter: prou seriós per informar, prou viu per no adormir el lector.", CGRect(x:42,y:145,width:500,height:65), 12, blue, true)
pageEnd(1)

pageStart("pàgines inicials", "Obre amb una idea,\nno amb deu trossets.")
entry(pdf,"2","Editorial / sumari","SUBSTITUEIX LA COLUMNA “D’ON SURT TOT AIXÒ” PER UN BLOC GRAN","Aquesta revista parteix d’una pregunta senzilla: què necessita un gat per sentir que la casa també és seva? No n’hi ha prou amb menjar, una safata i una joguina. Un gat llegeix l’espai amb el cos: busca punts alts, refugis, rutes de pas i llocs on poder observar sense ser molestat.\n\nLes pàgines següents combinen informació, observació i petites decisions domèstiques. No és un manual per fer-ho perfecte. És una invitació a mirar millor.",500)
entry(pdf,"3","Els vuit caps / Ho sabies?","CONVERTEIX LES MINI-FITXES EN DOS BLOCS DE LECTURA","La raça pot donar pistes sobre el pelatge, la mida o alguns trets físics, però no porta el caràcter escrit de sèrie. El temperament depèn molt més de la genètica individual, la socialització, l’experiència i el context.\n\nUn gat pot ser reservat i afectuós, actiu i prudent, o totes aquestes coses en un mateix dia. Llegir-lo és més útil que etiquetar-lo.",270)
pageEnd(2)

pageStart("pàgines de conducta", "Que el text tingui\nalguna cosa a dir.")
entry(pdf,"4","Glossari de gestos / pelatge i raça","OCUPA L’ESPAI BLANC INFERIOR AMB UN ARTICLE DE 3 BLOCS","Un gest mai no parla sol. Les orelles, la cua, la tensió del cos i la situació formen una frase sencera. Un parpelleig lent pot indicar calma, però unes orelles cap enrere poden explicar que el mateix contacte ja no li fa gràcia.\n\nEl pelatge descriu l’aparença; no prediu el caràcter. I una raça no substitueix mai l’observació. Abans de preguntar “de quina raça és?”, pregunta’t “què està intentant dir?”.\n\nAixò és el que fa interessant conviure amb un gat: no és un qüestionari resolt, és una conversa que canvia.",500)
entry(pdf,"5","Quan són petits","REEMPLAÇA LA ZONA DRETA BUIDA PER UN BLOC SOBRE SOCIALITZACIÓ","La finestra de socialització és curta, però no és una cursa. Un cadell necessita contacte gradual amb persones, sons, superfícies i rutines. L’objectiu no és exposar-lo a tot, sinó donar-li experiències previsibles i sortides segures.\n\nEl joc també educa: perseguir, saltar i capturar li permet practicar habilitats sense convertir les mans en una joguina. Si el cansament arriba, el millor aprenentatge és parar.",275)
pageEnd(3)

pageStart("salut i rutina", "Més context.\nMenys llistes soltes.")
entry(pdf,"6","Quan són adults","SUBSTITUEIX LA COLUMNA BUIDA I AMPLIA EL BLOC DE JOC","Quan un gat creix, la rutina es converteix en una forma de seguretat. Menjar a hores semblants, tenir llocs de descans coneguts i poder anticipar els sorolls de casa redueix la necessitat d’estar sempre en alerta.\n\nEl joc d’adult no és infantil: és una manera de mantenir el cos actiu i la ment ocupada. Alterna persecució, captura i recompensa. Si només mous una joguina davant seu durant vint minuts, això no és una caça: és una reunió que podria haver estat un correu.",500)
entry(pdf,"7","Vacunes","MANTÉ LA TAULA I CONVERTEIX LA COLUMNA DRETA EN TEXT EXPLICATIU","La vacunació protegeix contra infeccions importants i s’ha d’adaptar a l’edat, la salut i l’estil de vida de cada gat. Un animal que viu dins de casa també pot estar exposat a alguns agents infecciosos, perquè les persones, les sabates o altres animals poden portar-los a l’interior.\n\nEl calendari no és universal: el veterinari decideix les pautes i els reforços. Guarda la cartilla, pregunta què s’està administrant i explica qualsevol canvi de salut abans de vacunar.",275)
pageEnd(4)

pageStart("espai i sentits", "Aquí pots fer\ncréixer la revista.")
entry(pdf,"8","Nomes etullar? / la casa","MANTÉ LA QUADRÍCULA D’IMATGES I SUBSTITUEIX LA TAULA PETITA","Una casa adaptada no és una casa plena de coses. És una casa amb opcions. Un lloc alt per observar, un refugi on desaparèixer, una superfície per gratar i una ruta que no quedi tallada cada vegada que algú obre una porta.\n\nLa distribució importa més que la quantitat. Un rascador al costat del sofà té més possibilitats d’èxit que un rascador car abandonat en un racó. El disseny, estimada, també és estratègia.",500)
entry(pdf,"9","Com veu el teu gat","DEIXA EL DIAGRAMA I SUBSTITUEIX EL TEXT DRET PER 4 PARÀGRAFS","Els gats tenen una visió adaptada al moviment i a la poca llum. La seva retina té molts bastons, i el tapetum lucidum ajuda a reflectir la llum dins de l’ull; per això els ulls poden brillar a la foscor.\n\nNo veuen en blanc i negre: perceben sobretot blaus i grocs, mentre que alguns vermells i taronges poden semblar més apagats. La seva agudesa és menor que la nostra, però el camp visual és ampli.\n\nEs creu que poden captar una part de l’ultraviolat. La teoria que això els permet veure línies de Blaschko en humans no té proves directes: curiosa, sí; demostrada, no.",275)
pageEnd(5)

pageStart("alertes i final", "El final no pot\nser una migdiada.")
entry(pdf,"10","Senyals d’alerta","CONVERTEIX ELS TRES REQUADRES EN TRES BLOCS MÉS DENSOS","Els canvis de conducta sovint són la primera pista que alguna cosa no va bé. Menjar menys, amagar-se més, deixar de saltar o canviar la manera d’utilitzar la safata són senyals que mereixen atenció.\n\nNo cal esperar que el problema sigui espectacular: els gats poden dissimular el dolor. Observar cada dia permet detectar abans allò que no encaixa.",500)
entry(pdf,"11","Els extres / per endur-se","REEMPLAÇA ELS BUITS PER UNA GUIA DE JOC, OLFACTE I DESCANS","L’enriquiment no consisteix a comprar més. Consisteix a oferir reptes petits: una joguina que desapareix, una olor nova, una capsa, menjar repartit o una finestra segura. Canvia els objectes, no les regles.\n\nTambé compta no fer res. Dormir sense interrupcions, escollir una distància i tenir un lloc on retirar-se són formes de benestar. Un gat entretingut no és un gat permanentment estimulat: és un gat que pot triar.",275)
entry(pdf,"12","Souvenir / tancament","CONVERTEIX LA PÀGINA FINAL EN UN TANCAMENT DE 3 BLOCS","Entendre un gat no és aprendre una llista de gestos i marcar-los com a resolts. És mirar què repeteix, què evita i què canvia quan el seu entorn canvia.\n\nUna llar amable no és perfecta: és flexible. Té lloc per al gat, però també per a les persones que hi viuen. I quan això funciona, la casa deixa de ser un decorat i es converteix en territori compartit.\n\nTanca amb una pregunta gran: què podria fer avui aquesta casa perquè el gat hi estigués una mica millor?",55)
pageEnd(6)

pdf.closePDF()
print(out.path)
