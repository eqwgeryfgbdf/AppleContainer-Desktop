import AppKit
import Foundation

// Publish only an exact screen capture plus opaque masks over AX-reported host names.
// No UI text, measurements or container state are reconstructed.
let args=CommandLine.arguments
 guard args.count==4 else{fatalError("Usage: redact-capture raw.png metadata.json output.png")}
let meta=try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:args[2]))) as! [String:Any]
let bounds=meta["bounds"] as! [String:Double],rects=meta["privateRects"] as! [[String:Double]]
guard !rects.isEmpty,let raw=NSBitmapImageRep(data:try Data(contentsOf:URL(fileURLWithPath:args[1]))),let source=raw.cgImage else{fatalError("Missing screenshot or privacy rectangles")}
let width=source.width,height=source.height,sx=Double(source.width)/bounds["Width"]!,sy=Double(source.height)/bounds["Height"]!
guard abs(sx-sy)<0.02,let context=CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else{fatalError("Capture geometry mismatch")}
context.draw(source,in:CGRect(x:0,y:0,width:width,height:height))
context.setFillColor(CGColor(gray:0.82,alpha:1))
for r in rects {
    let x=(r["x"]!-3)*sx,y=(r["y"]!-2)*sy,w=(r["width"]!+6)*sx,h=(r["height"]!+4)*sy
    guard x>=0,y>=0,x+w<=Double(width),y+h<=Double(height) else{fatalError("Privacy rectangle out of bounds")}
    context.fill(CGRect(x:x,y:Double(height)-y-h,width:w,height:h))
}
let result=NSBitmapImageRep(cgImage:context.makeImage()!)
try result.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:args[3]))
print("Redacted \(rects.count) host-name regions; \(width)×\(height)")
