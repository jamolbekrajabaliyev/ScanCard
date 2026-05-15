//
//  CardScanType.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 24/02/26.
//


import UIKit
import AVFoundation
import Vision
import ImageIO


public enum CardScanType {
    case addCard
    case transfer
    case standart
    
    var tag: Int {
        switch self {
        case .addCard: return 2000
        case .transfer: return 2001
        case .standart: return 2002
        }
    }
    
    init(tag: Int) {
        switch tag {
        case 2000: self = .addCard
        case 2001: self = .transfer
        case 2002: self = .standart
        default :  self = .addCard
        }
    }
    
    var title: String {
        switch self {
        case .addCard: return "Scan - Add card"
        case .transfer: return "Scan - Transfer"
        case .standart: return "Scan - Standart"
        }
    }
    
    var color: UIColor {
        switch self {
        case .addCard: return .blue
        case .transfer: return .red
        case .standart: return .purple
        }
    }
}

public struct ScannedCardResult: Equatable {
    public let bank: String?
    public let proccessing: String?
    public let cardNumber: String?
    public let cardExpire: String?
    public let cardHolder: String?

    public init(bank: String?, proccessing: String?, cardNumber: String?, cardExpire: String?, cardHolder: String?) {
        self.bank = bank
        self.proccessing = proccessing
        self.cardNumber = cardNumber
        self.cardExpire = cardExpire
        self.cardHolder = cardHolder
    }
}

public protocol CardScannerDelegate: AnyObject {
    func onScanned(card: ScannedCardResult)
}


private final class CardFrameView: UIView {

    let numberLabel = UILabel()
    let holderLabel = UILabel()
    let expiryLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { nil }

    private func setup() {
        backgroundColor = UIColor.lightGray.withAlphaComponent(0.8)
        layer.cornerRadius = 16
        layer.masksToBounds = true

        numberLabel.font = .monospacedDigitSystemFont(ofSize: 22, weight: .semibold)
        numberLabel.textColor = .white
        numberLabel.textAlignment = .left
        numberLabel.numberOfLines = 1

        holderLabel.font = .systemFont(ofSize: 12, weight: .medium)
        holderLabel.textColor = .white.withAlphaComponent(0.95)
        holderLabel.textAlignment = .left
        holderLabel.numberOfLines = 1

        expiryLabel.font = .systemFont(ofSize: 12, weight: .medium)
        expiryLabel.textColor = .white.withAlphaComponent(0.95)
        expiryLabel.textAlignment = .right
        expiryLabel.numberOfLines = 1

        addSubview(numberLabel)
        addSubview(holderLabel)
        addSubview(expiryLabel)

        numberLabel.translatesAutoresizingMaskIntoConstraints = false
        holderLabel.translatesAutoresizingMaskIntoConstraints = false
        expiryLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            numberLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            numberLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            numberLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 8),

            holderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            holderLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
            holderLabel.trailingAnchor.constraint(lessThanOrEqualTo: expiryLabel.leadingAnchor, constant: -12),

            expiryLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            expiryLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
            expiryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])

        setScanningState()
    }

    func setScanningState() {
        numberLabel.text = "•••• •••• •••• ••••"
        holderLabel.text = "CARD HOLDER"
        expiryLabel.text = "MM/YY"
    }

    func set(number: String?, holder: String?, expiry: String?) {
        numberLabel.text = number ?? "•••• •••• •••• ••••"
        holderLabel.text = (holder?.isEmpty == false) ? holder : "CARD HOLDER"
        expiryLabel.text = (expiry?.isEmpty == false) ? expiry : "MM/YY"
    }
}


private final class CardConfirmViewController: UIViewController {

    private let initial: ScannedCardResult
    private let onConfirm: (ScannedCardResult) -> Void

    private let numberField = UITextField()
    private let expiryField = UITextField()
    private let holderField = UITextField()

    init(initial: ScannedCardResult, onConfirm: @escaping (ScannedCardResult) -> Void) {
        self.initial = initial
        self.onConfirm = onConfirm
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.text = "Confirm card"
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)

        numberField.borderStyle = .roundedRect
        numberField.keyboardType = .numberPad
        numberField.placeholder = "Card number"

        expiryField.borderStyle = .roundedRect
        expiryField.keyboardType = .numbersAndPunctuation
        expiryField.placeholder = "MM/YY"

        holderField.borderStyle = .roundedRect
        holderField.autocapitalizationType = .words
        holderField.placeholder = "Card holder"

        numberField.text = initial.cardNumber
        expiryField.text = initial.cardExpire
        holderField.text = initial.cardHolder

        let confirm = UIButton(type: .system)
        confirm.setTitle("Confirm", for: .normal)
        confirm.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        confirm.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, numberField, expiryField, holderField, confirm])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
        ])
    }

    @objc private func confirmTapped() {
        let cleanedNumber = numberField.text?.filter(\.isNumber)
        let result = ScannedCardResult(
            bank: initial.bank,
            proccessing: initial.proccessing,
            cardNumber: cleanedNumber,
            cardExpire: expiryField.text,
            cardHolder: holderField.text
        )
        onConfirm(result)
    }
}


public final class CardScannerViewController: UIViewController {


    public weak var delegate: CardScannerDelegate?
    public let scanType: CardScanType


    private let detector: UCardDetector
    private let panExtractor = CardPANExtractor()

    private let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let queue = DispatchQueue(label: "card.scanner.frames", qos: .userInitiated)

    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var cameraPosition: AVCaptureDevice.Position = .back


    private lazy var textRequest: VNRecognizeTextRequest = {
        let req = VNRecognizeTextRequest(completionHandler: self.handleText(request:error:))
        req.recognitionLevel = .accurate
        req.usesLanguageCorrection = false
        req.recognitionLanguages = ["en-US"]
        req.minimumTextHeight = 0.02
        return req
    }()


    private var lastUpdateAt: CFTimeInterval = 0

    private var stablePAN: String?
    private var stabilityCounter: Int = 0
    private let stabilityThreshold: Int = 3
    private var excluding : Set<String> = []
    private var isFlowCompleted = false


    private let dimView = UIView()
    private let cardView = CardFrameView()


    public init(scanType: CardScanType, delegate: CardScannerDelegate?) {
        self.detector = UCardDetector()
        self.scanType = scanType
        self.delegate = delegate
        super.init(nibName: nil, bundle: nil)

    }
    
    func max(a: Int, b: Int) -> Int {
        return a > b ? a : b
     }

    required init?(coder: NSCoder) { nil }


    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        setupPreview()
        setupOverlay()
        setupCameraSession()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        requestCameraAndStartIfPossible()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        session.stopRunning()
    }

    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }


    private func setupPreview() {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        previewLayer = layer
    }

    private func setupOverlay() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        dimView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dimView)

        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)

        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            cardView.heightAnchor.constraint(equalTo: cardView.widthAnchor, multiplier: 1.0 / 1.586)
        ])
    }


    private func requestCameraAndStartIfPossible() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            startSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard granted else { return }
                    self?.startSession()
                }
            }
        default:
            break
        }
    }

    private func startSession() {
        guard !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }
    }


    private func setupCameraSession() {
        session.beginConfiguration()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            session.commitConfiguration()
            return
        }

        cameraPosition = device.position

        do {
            let input = try AVCaptureDeviceInput(device: device)
            guard session.canAddInput(input) else {
                session.commitConfiguration()
                return
            }
            session.addInput(input)
        } catch {
            session.commitConfiguration()
            return
        }

        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.setSampleBufferDelegate(self, queue: queue)

        guard session.canAddOutput(videoOutput) else {
            session.commitConfiguration()
            return
        }
        session.addOutput(videoOutput)

        if let connection = videoOutput.connection(with: .video) {
            connection.videoOrientation = .portrait
        }

        session.commitConfiguration()
    }


    private func handleText(request: VNRequest, error: Error?) {
        guard error == nil else { return }
        guard !isFlowCompleted else { return }

        guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
        let strings = observations.compactMap { $0.topCandidates(1).first?.string }
        guard !strings.isEmpty else { return }

        guard let candidatePAN = panExtractor.extractPAN(from: strings) else { return }
        let pan = candidatePAN.filter(\.isNumber)

        guard pan.count == 16 else {
            resetStabilityAndUIIfNeeded()
            return
        }
        guard panExtractor.isValidLuhn(pan) else {
            resetStabilityAndUIIfNeeded()
            return
        }

        if pan == stablePAN {
            stabilityCounter += 1
        } else {
            stablePAN = pan
            stabilityCounter = 1
        }
        guard stabilityCounter >= stabilityThreshold else { return }
        excluding.removeAll()
        let detection = detector.detect(from: pan)
        let bankTitle = detection.bank?.title
        let procTitle = detection.proc?.title
        excluding.insert((bankTitle ?? "").uppercased())
        excluding.insert((procTitle ?? "").uppercased())

        let (expiry, holder) = extractExpiryAndHolder(from: strings)

        DispatchQueue.main.async {
            self.cardView.set(number: self.maskPAN(pan), holder: holder, expiry: expiry)
        }

        let result = ScannedCardResult(
            bank: bankTitle,
            proccessing: procTitle,
            cardNumber: pan,
            cardExpire: expiry,
            cardHolder: holder
        )

        switch scanType {
        case .transfer:
            completeFlow(with: result, presentConfirm: false)

        case .standart:
            completeFlow(with: result, presentConfirm: false)

        case .addCard:
            completeFlow(with: result, presentConfirm: true)
        }
    }

    private func completeFlow(with result: ScannedCardResult, presentConfirm: Bool) {
        isFlowCompleted = true
        session.stopRunning()

        DispatchQueue.main.async {
            if presentConfirm {
                let confirm = CardConfirmViewController(initial: result) { [weak self] confirmed in
                    guard let self else { return }
                    self.delegate?.onScanned(card: confirmed)
                    self.dismiss(animated: true)
                }
                self.present(confirm, animated: true)
            } else {
                self.delegate?.onScanned(card: result)
                self.dismiss(animated: true)
            }
        }
    }

    private func resetStabilityAndUIIfNeeded() {
        stablePAN = nil
        stabilityCounter = 0
        DispatchQueue.main.async {
            if self.cardView.numberLabel.text == "•••• •••• •••• ••••" { return }
            self.cardView.setScanningState()
        }
    }


    private func extractExpiryAndHolder(from strings: [String]) -> (expiry: String?, holder: String?) {
        let expiry = strings.compactMap(findExpiry(in:)).first

        let holder = strings
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 3 }
            .first(where: isLikelyHolderName(_:))

        return (expiry, holder)
    }

    private func findExpiry(in s: String) -> String? {
        let t = s.replacingOccurrences(of: " ", with: "")
        let candidates = extractDateLikeTokens(from: t)
        return candidates.first(where: isValidExpiryToken(_:))
    }

    private func extractDateLikeTokens(from s: String) -> [String] {
        var out: [String] = []
        var current = ""
        for ch in s {
            if ch.isNumber || ch == "/" {
                current.append(ch)
            } else {
                if current.contains("/") { out.append(current) }
                current = ""
            }
        }
        if current.contains("/") { out.append(current) }
        return out
    }

    private func isValidExpiryToken(_ token: String) -> Bool {
        let parts = token.split(separator: "/")
        guard parts.count == 2 else { return false }
        guard let mm = Int(parts[0]), (1...12).contains(mm) else { return false }
        let yy = parts[1]
        return yy.count == 2 || yy.count == 4
    }

    private func isLikelyHolderName(_ s: String) -> Bool {
        let upper = s.uppercased()
        if upper.contains("VALID") || upper.contains("THRU") || upper.contains("GOOD") { return false }
        if upper.contains("CARD") || upper.contains("HOLDER") { return false }
        for exlude in excluding { if upper.contains(exlude.uppercased()) { return false } }
        if s.contains("/") { return false }
        if s.rangeOfCharacter(from: .decimalDigits) != nil { return false }

        let letters = s.filter { $0.isLetter || $0 == " " }
        guard letters.count >= 5 else { return false }

        let words = s.split(separator: " ").filter { !$0.isEmpty }
        if words.count >= 2 { return true }

        let upperCount = s.filter { $0.isLetter && String($0) == String($0).uppercased() }.count
        let letterCount = s.filter(\.isLetter).count
        if letterCount > 0, Double(upperCount) / Double(letterCount) > 0.6 { return true }

        return false
    }


    private func maskPAN(_ pan: String) -> String {
        // Show first 6 + last 4
        let digits = pan.filter(\.isNumber)
        guard digits.count >= 10 else { return digits }

        let combined = digits

        return stride(from: 0, to: combined.count, by: 4).map { idx in
            let start = combined.index(combined.startIndex, offsetBy: idx)
            let end = combined.index(start, offsetBy: min(4, combined.distance(from: start, to: combined.endIndex)))
            return String(combined[start..<end])
        }.joined(separator: " ")
    }


    private func exifOrientation(for deviceOrientation: UIDeviceOrientation,
                                 cameraPosition: AVCaptureDevice.Position) -> CGImagePropertyOrientation {

        switch deviceOrientation {
        case .portrait:
            return cameraPosition == .front ? .leftMirrored : .right
        case .portraitUpsideDown:
            return cameraPosition == .front ? .rightMirrored : .left
        case .landscapeLeft:
            return cameraPosition == .front ? .downMirrored : .up
        case .landscapeRight:
            return cameraPosition == .front ? .upMirrored : .down
        default:
            return cameraPosition == .front ? .leftMirrored : .right
        }
    }
}

extension CardScannerViewController: AVCaptureVideoDataOutputSampleBufferDelegate {

    public func captureOutput(_ output: AVCaptureOutput,
                              didOutput sampleBuffer: CMSampleBuffer,
                              from connection: AVCaptureConnection) {

        let now = CACurrentMediaTime()
        guard now - lastUpdateAt > 0.20 else { return }
        lastUpdateAt = now

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let exif = exifOrientation(for: UIDevice.current.orientation, cameraPosition: cameraPosition)

        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: exif,
            options: [:]
        )

        do {
            try handler.perform([textRequest])
        } catch {
            print("❌ handler.perform failed:", error)
        }
    }
}
