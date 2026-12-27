import Cocoa
let folder=CommandLine.arguments[1]
for base in [16,32,128,256,512]{
for retina in [1,2]{
let n=base*retina
let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
let c=NSGraphicsContext(bitmapImageRep:rep)!
NSGraphicsContext.current=c
c.cgContext.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat,_ a:Int,_ b:Int){
 func rgb(_ i:Int)->NSColor{NSColor(srgbRed:CGFloat(i>>16)/255,green:CGFloat((i>>8)&255)/255,blue:CGFloat(i&255)/255,alpha:1)}
 let path=NSBezierPath(roundedRect:NSRect(x:x,y:y,width:w,height:h),xRadius:r,yRadius:r)
 NSGradient(starting:rgb(a),ending:rgb(b))!.draw(in:path,angle:76)
}
rect(100,95,824,824,187,0x151626,0x444a66)
rect(104,99,816,816,184,0x0b0c19,0x292b43)
rect(161,366,702,292,96,0x509bff,0x68ffd6)
rect(180,385,664,254,78,0x090a14,0x131923)
for (i,h) in [60,110,172,94,48,92,138,70,48].enumerated(){
 rect(239+CGFloat(i)*64,512-CGFloat(h)/2,32,CGFloat(h),16,i<5 ? 0x1aeea2:0x639bff,i<5 ? 0x97ffeb:0xb6baff)
}
let path="\(folder)/icon_\(base)x\(base)"+(retina==2 ? "@2x":"")+".png"
try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:path))
}}
