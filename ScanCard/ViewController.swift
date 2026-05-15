//
//  ViewController.swift
//  ScanCard
//
//  Created by Leon on 5/11/26.
//

import UIKit
 
class ViewController: UIViewController, CardScannerDelegate {
 
    let buttonTypes = [CardScanType.addCard, .standart, .transfer]
  
    private let logoLabel     = UILabel()
    private let subtitleLabel = UILabel()
    private var scanButtons: [UIButton] = []
    private let historyButton = UIButton(type: .system)
    private let statsLabel    = UILabel()
  
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        title = "Card Scanner"
        setupBackground()
        setupLogo()
        setupScanButtons()
        setupHistoryButton()
        setupStats()
    }
 
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateStats()
    }
  
    private func setupBackground() {
        let gradLayer = CAGradientLayer()
        gradLayer.colors = [
            UIColor.systemBackground.cgColor,
            UIColor.systemBlue.withAlphaComponent(0.06).cgColor
        ]
        gradLayer.startPoint = CGPoint(x: 0, y: 0)
        gradLayer.endPoint   = CGPoint(x: 1, y: 1)
        gradLayer.frame      = view.bounds
        view.layer.insertSublayer(gradLayer, at: 0)
    }
 
    private func setupLogo() {
        let icon = UIImageView(image: UIImage(systemName: "creditcard.fill"))
        icon.tintColor = .systemBlue
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
 
        logoLabel.text = "CardScan"
        logoLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        logoLabel.textColor = .label
 
        subtitleLabel.text = "Scan Uzbekistan cards quickly and accurately"
        subtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center
 
        statsLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        statsLabel.textColor = .systemBlue
        statsLabel.textAlignment = .center
 
        let titleStack = UIStackView(arrangedSubviews: [icon, logoLabel, subtitleLabel, statsLabel])
        titleStack.axis      = .vertical
        titleStack.spacing   = 6
        titleStack.alignment = .center
        titleStack.translatesAutoresizingMaskIntoConstraints = false
 
        view.addSubview(titleStack)
 
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 52),
            icon.heightAnchor.constraint(equalToConstant: 52),
 
            titleStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            titleStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])
    }
 
    private func setupScanButtons() {
        let configs: [(type: CardScanType, icon: String, description: String)] = [
            (.addCard,  "plus.rectangle.on.rectangle", "Add card — with confirmation screen"),
            (.standart, "viewfinder.rectangular",      "Simple scan — fast"),
            (.transfer, "arrow.left.arrow.right",      "Transfer — number only"),
        ]
 
        let stack = UIStackView()
        stack.axis    = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
 
        for cfg in configs {
            let btn = ScanActionButton(type: cfg.type, icon: cfg.icon, description: cfg.description)
            btn.heightAnchor.constraint(equalToConstant: 72).isActive = true
            btn.addTarget(self, action: #selector(onScanTap(_:)), for: .touchUpInside)
            btn.tag = cfg.type.tag
            stack.addArrangedSubview(btn)
            scanButtons.append(btn)
        }

        view.addSubview(stack)
 
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }
 
    private func setupHistoryButton() {
        var cfg = UIButton.Configuration.filled()
        cfg.baseBackgroundColor = .systemIndigo
        cfg.baseForegroundColor = .white
        cfg.cornerStyle         = .large
        cfg.image               = UIImage(systemName: "clock.arrow.circlepath")
        cfg.imagePadding        = 8
        cfg.title               = "Scan history"
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs; a.font = UIFont.systemFont(ofSize: 16, weight: .semibold); return a
        }
 
        historyButton.configuration = cfg
        historyButton.addTarget(self, action: #selector(openHistory), for: .touchUpInside)
        historyButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(historyButton)
 
        NSLayoutConstraint.activate([
            historyButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            historyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            historyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            historyButton.heightAnchor.constraint(equalToConstant: 54),
        ])
    }
 
    private func setupStats() {
    }
 
    private func updateStats() {
        let all = ScanHistoryStore.shared.loadAll()
        if all.isEmpty {
            statsLabel.text = ""
        } else {
            let favCount = all.filter(\.isFavourite).count
            statsLabel.text = "Total: \(all.count) cards  •  \(favCount) favorites"
        }
    }
  
    @objc private func onScanTap(_ sender: UIButton) {
        let type = CardScanType(tag: sender.tag)
        let vc = CardScannerViewController(scanType: type, delegate: self)
        present(vc, animated: true)
 
        UIView.animate(withDuration: 0.10, animations: { sender.transform = CGAffineTransform(scaleX: 0.96, y: 0.96) }) { _ in
            UIView.animate(withDuration: 0.10) { sender.transform = .identity }
        }
    }
 
    @objc private func openHistory() {
        let nav = UINavigationController(rootViewController: HistoryViewController())
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }
  
    func onScanned(card: ScannedCardResult) {
        ScanHistoryStore.shared.append(card)
        print("Scan saved:", card.cardNumber ?? "-")
    }
}
 
  
private final class ScanActionButton: UIButton {
 
    private let iconView   = UIImageView()
    private let titleLbl   = UILabel()
    private let descLbl    = UILabel()
    private let chevron    = UIImageView(image: UIImage(systemName: "chevron.right"))
    private let accentStrip = UIView()
 
    init(type: CardScanType, icon: String, description: String) {
        super.init(frame: .zero)
 
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 16
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.07
        layer.shadowOffset  = CGSize(width: 0, height: 3)
        layer.shadowRadius  = 8
 
        accentStrip.backgroundColor = type.color
        accentStrip.layer.cornerRadius = 3
        accentStrip.translatesAutoresizingMaskIntoConstraints = false
 
        iconView.image = UIImage(systemName: icon)
        iconView.tintColor = type.color
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
 
        titleLbl.text  = type.title
        titleLbl.font  = .systemFont(ofSize: 15, weight: .semibold)
        titleLbl.textColor = .label
 
        descLbl.text  = description
        descLbl.font  = .systemFont(ofSize: 11, weight: .regular)
        descLbl.textColor = .secondaryLabel
        descLbl.numberOfLines = 1
 
        chevron.tintColor = .tertiaryLabel
        chevron.contentMode = .scaleAspectFit
        chevron.translatesAutoresizingMaskIntoConstraints = false
 
        let labelStack = UIStackView(arrangedSubviews: [titleLbl, descLbl])
        labelStack.axis    = .vertical
        labelStack.spacing = 2
 
        let mainStack = UIStackView(arrangedSubviews: [iconView, labelStack, chevron])
        mainStack.axis      = .horizontal
        mainStack.spacing   = 14
        mainStack.alignment = .center
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.isUserInteractionEnabled = false
 
        addSubview(accentStrip)
        addSubview(mainStack)
 
        NSLayoutConstraint.activate([
            accentStrip.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            accentStrip.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            accentStrip.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
            accentStrip.widthAnchor.constraint(equalToConstant: 4),
 
            iconView.widthAnchor.constraint(equalToConstant: 28),
            iconView.heightAnchor.constraint(equalToConstant: 28),
            chevron.widthAnchor.constraint(equalToConstant: 14),
 
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 22),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            mainStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
        ])
    }
 
    required init?(coder: NSCoder) { nil }
 
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.alpha = self.isHighlighted ? 0.75 : 1.0
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
            }
        }
    }
}
