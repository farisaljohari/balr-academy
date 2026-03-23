//
//  NotificationService.swift
//  NotificationServiceExtension
//
//  Created by faris aljohari on 3/13/26.
//

import UIKit
import UserNotifications

class NotificationService: UNNotificationServiceExtension {

    var contentHandler: ((UNNotificationContent) -> Void)?
    var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        self.contentHandler = contentHandler
        bestAttemptContent = (request.content.mutableCopy() as? UNMutableNotificationContent)

        guard let bestAttemptContent = bestAttemptContent else {
            contentHandler(request.content)
            return
        }

        let title = bestAttemptContent.title
        let body = bestAttemptContent.body

        // Try to download server-generated banner first (from FCM imageUrl)
        if let imageUrlString = bestAttemptContent.userInfo["imageUrl"] as? String,
           !imageUrlString.isEmpty,
           let imageUrl = URL(string: imageUrlString) {
            downloadImage(from: imageUrl) { [weak self] localUrl in
                if let localUrl = localUrl {
                    self?.attachImage(fileUrl: localUrl, to: bestAttemptContent, contentHandler: contentHandler)
                } else {
                    // Download failed — generate locally
                    self?.generateAndAttachLocalBanner(title: title, body: body, to: bestAttemptContent, contentHandler: contentHandler)
                }
            }
        } else {
            // No server banner URL — generate locally
            generateAndAttachLocalBanner(title: title, body: body, to: bestAttemptContent, contentHandler: contentHandler)
        }
    }

    override func serviceExtensionTimeWillExpire() {
        if let contentHandler = contentHandler, let bestAttemptContent = bestAttemptContent {
            contentHandler(bestAttemptContent)
        }
    }

    // MARK: - Download server-generated banner

    private func downloadImage(from url: URL, completion: @escaping (URL?) -> Void) {
        let task = URLSession.shared.downloadTask(with: url) { tempUrl, response, error in
            guard error == nil,
                  let tempUrl = tempUrl,
                  let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                completion(nil)
                return
            }

            let destUrl = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension("png")

            do {
                try FileManager.default.moveItem(at: tempUrl, to: destUrl)
                completion(destUrl)
            } catch {
                completion(nil)
            }
        }
        task.resume()
    }

    // MARK: - Local banner generation (fallback)

    private func generateAndAttachLocalBanner(
        title: String,
        body: String,
        to content: UNMutableNotificationContent,
        contentHandler: @escaping (UNNotificationContent) -> Void
    ) {
        let logoImage = UIImage(named: "balr_notification_logo")

        if let brandedImage = generatePremiumBanner(title: title, body: body, logo: logoImage),
           let fileUrl = saveImageToTmp(brandedImage) {
            attachImage(fileUrl: fileUrl, to: content, contentHandler: contentHandler)
        } else {
            contentHandler(content)
        }
    }

    // MARK: - Premium banner generation (1200×628 equivalent at 3x)

    private func generatePremiumBanner(title: String, body: String, logo: UIImage?) -> UIImage? {
        let scale: CGFloat = 3.0
        let size = CGSize(width: 400 * scale, height: 209 * scale)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            let ctx = context.cgContext
            let w = size.width
            let h = size.height

            // ── 1. Deep black gradient background ──
            let bgColors = [
                UIColor(red: 0, green: 0, blue: 0, alpha: 1).cgColor,
                UIColor(red: 0.02, green: 0.02, blue: 0.02, alpha: 1).cgColor,
                UIColor(red: 0.04, green: 0.04, blue: 0.04, alpha: 1).cgColor,
            ]
            let bgGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors as CFArray, locations: [0, 0.5, 1])!
            ctx.drawLinearGradient(bgGrad, start: .zero, end: CGPoint(x: w, y: h), options: [])

            // ── 2. Vignette edges ──
            drawVignette(ctx: ctx, width: w, height: h)

            // ── 3. Radial glow behind logo ──
            let glowX = w * 0.78
            let glowY = h * 0.48
            let glowColors = [
                UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0.12).cgColor,
                UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0.04).cgColor,
                UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0).cgColor,
            ]
            let glowGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: glowColors as CFArray, locations: [0, 0.4, 1])!
            ctx.drawRadialGradient(glowGrad, startCenter: CGPoint(x: glowX, y: glowY), startRadius: 0, endCenter: CGPoint(x: glowX, y: glowY), endRadius: 280 * scale / 3, options: [])

            // ── 4. Soft bloom lighting ──
            let bloomColors = [
                UIColor(white: 1, alpha: 0.02).cgColor,
                UIColor(white: 1, alpha: 0).cgColor,
            ]
            let bloomGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bloomColors as CFArray, locations: [0, 1])!
            ctx.drawRadialGradient(bloomGrad, startCenter: CGPoint(x: w * 0.35, y: h * 0.5), startRadius: 0, endCenter: CGPoint(x: w * 0.35, y: h * 0.5), endRadius: 300 * scale / 3, options: [])

            // ── 5. Floating gold particles with glow ──
            drawGoldParticles(ctx: ctx, width: w, height: h, scale: scale)

            // ── 6. Logo on the right ──
            drawLogo(ctx: ctx, logo: logo, width: w, height: h, scale: scale)

            // ── 7. Title text ──
            let titleFont = UIFont.systemFont(ofSize: 17 * scale, weight: .bold)
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: titleFont,
                .foregroundColor: UIColor.white,
            ]
            let titleShadow = NSShadow()
            titleShadow.shadowColor = UIColor(white: 0, alpha: 0.5)
            titleShadow.shadowBlurRadius = 8
            titleShadow.shadowOffset = CGSize(width: 0, height: 2)
            var titleAttrsWithShadow = titleAttrs
            titleAttrsWithShadow[.shadow] = titleShadow

            let titleRect = CGRect(
                x: 26 * scale,
                y: h * 0.15,
                width: w * 0.52,
                height: 50 * scale
            )
            (title as NSString).draw(in: titleRect, withAttributes: titleAttrsWithShadow)

            // ── 8. Subtitle/body text ──
            let bodyFont = UIFont.systemFont(ofSize: 11 * scale, weight: .regular)
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: bodyFont,
                .foregroundColor: UIColor(white: 1, alpha: 0.6),
            ]
            let bodyRect = CGRect(
                x: 26 * scale,
                y: h * 0.28,
                width: w * 0.52,
                height: 40 * scale
            )
            (body as NSString).draw(in: bodyRect, withAttributes: bodyAttrs)

            // ── 9. Gold accent line ──
            let accentGradColors = [
                UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0.6).cgColor,
                UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0).cgColor,
            ]
            let accentGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: accentGradColors as CFArray, locations: [0, 1])!
            ctx.saveGState()
            ctx.clip(to: CGRect(x: 26 * scale, y: h * 0.38, width: 100 * scale, height: 1.5 * scale / 3 * 3))
            ctx.drawLinearGradient(accentGrad, start: CGPoint(x: 26 * scale, y: 0), end: CGPoint(x: 126 * scale, y: 0), options: [])
            ctx.restoreGState()
        }
    }

    private func drawVignette(ctx: CGContext, width: CGFloat, height: CGFloat) {
        // Top
        let topColors = [UIColor(white: 0, alpha: 0.4).cgColor, UIColor(white: 0, alpha: 0).cgColor]
        let topGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: topColors as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(topGrad, start: .zero, end: CGPoint(x: 0, y: height * 0.15), options: [])

        // Bottom
        let botColors = [UIColor(white: 0, alpha: 0).cgColor, UIColor(white: 0, alpha: 0.4).cgColor]
        let botGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: botColors as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(botGrad, start: CGPoint(x: 0, y: height * 0.85), end: CGPoint(x: 0, y: height), options: [])

        // Left
        let leftColors = [UIColor(white: 0, alpha: 0.3).cgColor, UIColor(white: 0, alpha: 0).cgColor]
        let leftGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: leftColors as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(leftGrad, start: .zero, end: CGPoint(x: width * 0.08, y: 0), options: [])

        // Right
        let rightColors = [UIColor(white: 0, alpha: 0).cgColor, UIColor(white: 0, alpha: 0.3).cgColor]
        let rightGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: rightColors as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(rightGrad, start: CGPoint(x: width * 0.92, y: 0), end: CGPoint(x: width, y: 0), options: [])
    }

    private func drawGoldParticles(ctx: CGContext, width: CGFloat, height: CGFloat, scale: CGFloat) {
        let particles: [(x: CGFloat, y: CGFloat, r: CGFloat, a: CGFloat)] = [
            (0.15, 0.12, 4, 0.7),
            (0.25, 0.85, 3.5, 0.5),
            (0.68, 0.08, 5, 0.8),
            (0.82, 0.15, 6, 0.6),
            (0.90, 0.78, 4.5, 0.5),
            (0.72, 0.90, 5.5, 0.4),
            (0.10, 0.55, 2.5, 0.4),
            (0.35, 0.22, 3, 0.5),
            (0.55, 0.15, 2, 0.6),
            (0.88, 0.45, 3, 0.4),
            (0.78, 0.65, 2.5, 0.5),
            (0.62, 0.82, 3, 0.3),
            (0.20, 0.40, 1.5, 0.3),
            (0.42, 0.70, 1.5, 0.4),
            (0.58, 0.35, 1, 0.5),
            (0.75, 0.30, 2, 0.6),
            (0.85, 0.88, 1.5, 0.3),
            (0.30, 0.92, 2, 0.4),
            (0.48, 0.08, 1.5, 0.5),
            (0.95, 0.55, 2, 0.3),
        ]

        let goldColor = UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 1)
        let sf = scale / 3

        for p in particles {
            let px = width * p.x
            let py = height * p.y
            let pr = p.r * sf

            // Soft glow
            let glowColors = [
                goldColor.withAlphaComponent(p.a * 0.3).cgColor,
                goldColor.withAlphaComponent(0).cgColor,
            ]
            let glowGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: glowColors as CFArray, locations: [0, 1])!
            ctx.drawRadialGradient(glowGrad, startCenter: CGPoint(x: px, y: py), startRadius: 0, endCenter: CGPoint(x: px, y: py), endRadius: pr * 4, options: [])

            // Bright core
            ctx.setFillColor(goldColor.withAlphaComponent(p.a).cgColor)
            ctx.fillEllipse(in: CGRect(x: px - pr, y: py - pr, width: pr * 2, height: pr * 2))
        }
    }

    private func drawLogo(ctx: CGContext, logo: UIImage?, width: CGFloat, height: CGFloat, scale: CGFloat) {
        let logoSize: CGFloat = 66 * scale
        let logoX = width - logoSize - 33 * scale
        let logoY = (height - logoSize) / 2

        // Shadow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 8), blur: 40, color: UIColor(white: 0, alpha: 0.6).cgColor)

        if let logo = logo {
            logo.draw(in: CGRect(x: logoX, y: logoY, width: logoSize, height: logoSize))
        } else {
            // Text fallback
            let centerX = logoX + logoSize / 2
            let centerY = logoY + logoSize / 2

            ctx.setFillColor(UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 0.08).cgColor)
            ctx.fillEllipse(in: CGRect(x: logoX, y: logoY, width: logoSize, height: logoSize))

            let font = UIFont.systemFont(ofSize: 18 * scale, weight: .bold)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor(red: 0.79, green: 0.66, blue: 0.30, alpha: 1),
            ]
            let textSize = ("BALR" as NSString).size(withAttributes: attrs)
            ("BALR" as NSString).draw(
                at: CGPoint(x: centerX - textSize.width / 2, y: centerY - textSize.height / 2),
                withAttributes: attrs
            )
        }

        ctx.restoreGState()
    }

    // MARK: - File handling

    private func saveImageToTmp(_ image: UIImage) -> URL? {
        let tmpUrl = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("png")

        guard let data = image.pngData() else { return nil }

        do {
            try data.write(to: tmpUrl)
            return tmpUrl
        } catch {
            return nil
        }
    }

    private func attachImage(
        fileUrl: URL,
        to content: UNMutableNotificationContent,
        contentHandler: @escaping (UNNotificationContent) -> Void
    ) {
        do {
            let attachment = try UNNotificationAttachment(
                identifier: "balr-branded",
                url: fileUrl,
                options: [UNNotificationAttachmentOptionsThumbnailHiddenKey: true]
            )
            content.attachments = [attachment]
        } catch {
            // Failed to attach, deliver without image
        }
        contentHandler(content)
    }
}
