//
//  HistoryViewController.swift
//  ScanCard
//
//  Created by Leon on 5/11/26.
//


import UIKit
 
 
final class HistoryViewController: UIViewController {
 
 
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.register(CardHistoryCell.self, forCellReuseIdentifier: CardHistoryCell.reuseID)
        tv.dataSource = self
        tv.delegate   = self
        tv.backgroundColor = UIColor(named: "Background") ?? UIColor.systemGroupedBackground
        tv.separatorStyle = .none
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 120
        tv.contentInset.bottom = 24
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
 
    private let emptyView = EmptyHistoryView()
    private var segmentControl: UISegmentedControl!
 
 
    private var allCards: [StoredCard] = []
    private var displayedCards: [StoredCard] = []
 
    private enum SegmentIndex: Int {
        case all = 0, favourites = 1
    }
 
 
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigation()
        setupSegment()
        setupLayout()
    }
 
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }
 
 
    private func setupNavigation() {
        title = "Scan history"
        navigationController?.navigationBar.prefersLargeTitles = true
 
        let clearBtn = UIBarButtonItem(
            image: UIImage(systemName: "trash"),
            style: .plain,
            target: self,
            action: #selector(clearAll)
        )
        clearBtn.tintColor = .systemRed
        navigationItem.rightBarButtonItem = clearBtn
    }
 
    private func setupSegment() {
        segmentControl = UISegmentedControl(items: ["All", "Favourites"])
        segmentControl.selectedSegmentIndex = 0
        segmentControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        navigationItem.titleView = nil
    }
 
    private func setupLayout() {
        view.backgroundColor = UIColor.systemGroupedBackground
 
        let headerWrapper = UIView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 56))
        segmentControl.translatesAutoresizingMaskIntoConstraints = false
        headerWrapper.addSubview(segmentControl)
        NSLayoutConstraint.activate([
            segmentControl.leadingAnchor.constraint(equalTo: headerWrapper.leadingAnchor, constant: 16),
            segmentControl.trailingAnchor.constraint(equalTo: headerWrapper.trailingAnchor, constant: -16),
            segmentControl.centerYAnchor.constraint(equalTo: headerWrapper.centerYAnchor)
        ])
        tableView.tableHeaderView = headerWrapper
 
        view.addSubview(tableView)
        view.addSubview(emptyView)
        emptyView.translatesAutoresizingMaskIntoConstraints = false
 
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
 
            emptyView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
 
 
    private func reload() {
        allCards = ScanHistoryStore.shared.loadAll()
        applyFilter()
    }
 
    private func applyFilter() {
        let seg = SegmentIndex(rawValue: segmentControl.selectedSegmentIndex) ?? .all
        displayedCards = seg == .favourites
            ? allCards.filter(\.isFavourite)
            : allCards

        tableView.reloadData()

        emptyView.isHidden = !displayedCards.isEmpty
        tableView.isHidden = false 
    }
 
 
    @objc private func segmentChanged() {
        applyFilter()
    }
 
    @objc private func clearAll() {
        let alert = UIAlertController(
            title: "Delete All",
            message: "All scan history will be deleted. Do you want to continue?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            ScanHistoryStore.shared.deleteAll()
            self?.reload()
        })
        present(alert, animated: true)
    }
}
 
 
extension HistoryViewController: UITableViewDataSource {
 
    func numberOfSections(in tableView: UITableView) -> Int { 1 }
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        displayedCards.count
    }
 
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CardHistoryCell.reuseID, for: indexPath) as! CardHistoryCell
        cell.configure(with: displayedCards[indexPath.row])
        cell.onFavTap = { [weak self] in
            guard let self else { return }
            let card = self.displayedCards[indexPath.row]
            ScanHistoryStore.shared.toggleFavourite(id: card.id)
            self.reload()
        }
        return cell
    }
 
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let card = displayedCards[indexPath.row]
        ScanHistoryStore.shared.delete(id: card.id)
        reload()
    }
}
 
 
extension HistoryViewController: UITableViewDelegate {
 
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let card = displayedCards[indexPath.row]
        let detail = CardDetailViewController(card: card)
        navigationController?.pushViewController(detail, animated: true)
    }
 
    func tableView(_ tableView: UITableView,
                   titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        "Delete"
    }
}
 
 
 
final class CardHistoryCell: UITableViewCell {
    static let reuseID = "CardHistoryCell"
 
    var onFavTap: (() -> Void)?
 
    private let cardBg = UIView()
    private let gradientLayer = CAGradientLayer()
 
    private let procBadge  = UILabel()
    private let numberLabel = UILabel()
    private let bankLabel   = UILabel()
    private let dateLabel   = UILabel()
    private let expiryLabel = UILabel()
    private let holderLabel = UILabel()
    private let favButton   = UIButton(type: .system)
 
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }
    required init?(coder: NSCoder) { nil }
 
    private func setup() {
        backgroundColor = .clear
        selectionStyle  = .none
        contentView.backgroundColor = .clear
 
        cardBg.layer.cornerRadius = 18
        cardBg.layer.shadowColor  = UIColor.black.cgColor
        cardBg.layer.shadowOpacity = 0.18
        cardBg.layer.shadowOffset  = CGSize(width: 0, height: 6)
        cardBg.layer.shadowRadius  = 14
        cardBg.layer.masksToBounds = false
        cardBg.translatesAutoresizingMaskIntoConstraints = false
 
        gradientLayer.cornerRadius = 18
        cardBg.layer.insertSublayer(gradientLayer, at: 0)
 
        procBadge.font            = .systemFont(ofSize: 11, weight: .bold)
        procBadge.textColor       = .white
        procBadge.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        procBadge.layer.cornerRadius = 8
        procBadge.layer.masksToBounds = true
        procBadge.textAlignment   = .center
 
        numberLabel.font      = .monospacedDigitSystemFont(ofSize: 17, weight: .semibold)
        numberLabel.textColor = .white
        numberLabel.adjustsFontSizeToFitWidth = true
 
        bankLabel.font      = .systemFont(ofSize: 12, weight: .medium)
        bankLabel.textColor = UIColor.white.withAlphaComponent(0.80)
 
        dateLabel.font      = .systemFont(ofSize: 10, weight: .regular)
        dateLabel.textColor = UIColor.white.withAlphaComponent(0.60)
        dateLabel.textAlignment = .right
 
        expiryLabel.font      = .systemFont(ofSize: 11, weight: .medium)
        expiryLabel.textColor = UIColor.white.withAlphaComponent(0.85)
 
        // Holder
        holderLabel.font      = .systemFont(ofSize: 11, weight: .medium)
        holderLabel.textColor = UIColor.white.withAlphaComponent(0.85)
 
        favButton.tintColor = .systemYellow
        favButton.addTarget(self, action: #selector(favTapped), for: .touchUpInside)
 
        [cardBg].forEach { contentView.addSubview($0) }
        [procBadge, numberLabel, bankLabel, dateLabel, expiryLabel, holderLabel, favButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            cardBg.addSubview($0)
        }
        cardBg.translatesAutoresizingMaskIntoConstraints = false
 
        NSLayoutConstraint.activate([
            cardBg.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardBg.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            cardBg.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardBg.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardBg.heightAnchor.constraint(greaterThanOrEqualToConstant: 110),
 
            procBadge.topAnchor.constraint(equalTo: cardBg.topAnchor, constant: 14),
            procBadge.leadingAnchor.constraint(equalTo: cardBg.leadingAnchor, constant: 16),
            procBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 56),
            procBadge.heightAnchor.constraint(equalToConstant: 22),
 
            favButton.topAnchor.constraint(equalTo: cardBg.topAnchor, constant: 10),
            favButton.trailingAnchor.constraint(equalTo: cardBg.trailingAnchor, constant: -12),
            favButton.widthAnchor.constraint(equalToConstant: 36),
            favButton.heightAnchor.constraint(equalToConstant: 36),
 
            dateLabel.centerYAnchor.constraint(equalTo: procBadge.centerYAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: favButton.leadingAnchor, constant: -4),
 
            numberLabel.topAnchor.constraint(equalTo: procBadge.bottomAnchor, constant: 10),
            numberLabel.leadingAnchor.constraint(equalTo: cardBg.leadingAnchor, constant: 16),
            numberLabel.trailingAnchor.constraint(equalTo: cardBg.trailingAnchor, constant: -16),
 
            bankLabel.topAnchor.constraint(equalTo: numberLabel.bottomAnchor, constant: 4),
            bankLabel.leadingAnchor.constraint(equalTo: cardBg.leadingAnchor, constant: 16),
 
            holderLabel.leadingAnchor.constraint(equalTo: cardBg.leadingAnchor, constant: 16),
            holderLabel.bottomAnchor.constraint(equalTo: cardBg.bottomAnchor, constant: -14),
            holderLabel.topAnchor.constraint(greaterThanOrEqualTo: bankLabel.bottomAnchor, constant: 8),
 
            expiryLabel.trailingAnchor.constraint(equalTo: cardBg.trailingAnchor, constant: -16),
            expiryLabel.bottomAnchor.constraint(equalTo: cardBg.bottomAnchor, constant: -14),
        ])
    }
 
    func configure(with card: StoredCard) {
        let c = card.procColor
        let dark = UIColor(red: c.r * 0.55, green: c.g * 0.55, blue: c.b * 0.55, alpha: 1)
        let light = UIColor(red: min(c.r + 0.15, 1), green: min(c.g + 0.15, 1), blue: min(c.b + 0.15, 1), alpha: 1)
        gradientLayer.colors = [light.cgColor, dark.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint   = CGPoint(x: 1, y: 1)
 
        procBadge.text  = " \(card.proccessing?.uppercased() ?? "?") "
        numberLabel.text = card.maskedNumber
        bankLabel.text   = card.bank ?? ""
 
        let fmt = DateFormatter()
        fmt.dateFormat  = "dd.MM.yy HH:mm"
        dateLabel.text  = fmt.string(from: card.scannedAt)
 
        holderLabel.text = card.cardHolder ?? "CARD HOLDER"
        expiryLabel.text = card.cardExpire.map { "EXP \($0)" } ?? ""
 
        let starName = card.isFavourite ? "star.fill" : "star"
        favButton.setImage(UIImage(systemName: starName), for: .normal)
    }
 
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = cardBg.bounds
    }
 
    @objc private func favTapped() {
        onFavTap?()
        UIView.animate(withDuration: 0.12, animations: {
            self.favButton.transform = CGAffineTransform(scaleX: 1.35, y: 1.35)
        }) { _ in
            UIView.animate(withDuration: 0.10) {
                self.favButton.transform = .identity
            }
        }
    }
}
 
final class EmptyHistoryView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        let icon  = UIImageView(image: UIImage(systemName: "creditcard.and.123"))
        icon.tintColor = .secondaryLabel
        icon.contentMode = .scaleAspectFit
 
        let label = UILabel()
        label.text          = "No card has been scanned yet"
        label.font          = .systemFont(ofSize: 15, weight: .medium)
        label.textColor     = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
 
        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis      = .vertical
        stack.spacing   = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
 
        addSubview(stack)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 54),
            icon.heightAnchor.constraint(equalToConstant: 54),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        translatesAutoresizingMaskIntoConstraints = false
    }
    required init?(coder: NSCoder) { nil }
}
 

final class CardDetailViewController: UIViewController {
 
    private let card: StoredCard
 
    init(card: StoredCard) {
        self.card = card
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }
 
    override func viewDidLoad() {
        super.viewDidLoad()
        title = card.displayTitle
        view.backgroundColor = .systemGroupedBackground
        setupUI()
    }
 
    private func setupUI() {
        let cardView = LargeCardView(card: card)
        cardView.translatesAutoresizingMaskIntoConstraints = false
 
        let infoStack = UIStackView()
        infoStack.axis    = .vertical
        infoStack.spacing = 1
        infoStack.layer.cornerRadius = 14
        infoStack.layer.masksToBounds = true
        infoStack.translatesAutoresizingMaskIntoConstraints = false
 
        let rows: [(icon: String, label: String, value: String?)] = [
            ("creditcard",           "Card number",  card.cardNumber),
            ("building.columns",     "Bank",          card.bank),
            ("network",              "Processing",    card.proccessing),
            ("calendar.badge.clock", "Proceed",   card.cardExpire),
            ("person",               "Card holder",   card.cardHolder),
            ("clock",                "Scan date",    formattedDate(card.scannedAt)),
        ]
 
        rows.forEach { row in
            guard let val = row.value, !val.isEmpty else { return }
            let rowView = InfoRowView(icon: row.icon, label: row.label, value: val)
            infoStack.addArrangedSubview(rowView)
        }
 
        let copyBtn = UIButton(configuration: .filled())
        copyBtn.setTitle("Copy number", for: .normal)
        copyBtn.addTarget(self, action: #selector(copyNumber), for: .touchUpInside)
        copyBtn.translatesAutoresizingMaskIntoConstraints = false
 
        view.addSubview(cardView)
        view.addSubview(infoStack)
        view.addSubview(copyBtn)
 
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            cardView.heightAnchor.constraint(equalTo: cardView.widthAnchor, multiplier: 1.0/1.586),
 
            infoStack.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 24),
            infoStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            infoStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
 
            copyBtn.topAnchor.constraint(equalTo: infoStack.bottomAnchor, constant: 24),
            copyBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            copyBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            copyBtn.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
 
    @objc private func copyNumber() {
        UIPasteboard.general.string = card.cardNumber
        let banner = UIAlertController(title: "Copied", message: nil, preferredStyle: .alert)
        present(banner, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            banner.dismiss(animated: true)
        }
    }
 
    private func formattedDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "dd MMMM yyyy, HH:mm"
        fmt.locale = Locale(identifier: "uz_UZ")
        return fmt.string(from: date)
    }
}
  
private final class LargeCardView: UIView {
    init(card: StoredCard) {
        super.init(frame: .zero)
        layer.cornerRadius = 20
        layer.masksToBounds = true
 
        let c = card.procColor
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: min(c.r+0.15, 1), green: min(c.g+0.15, 1), blue: min(c.b+0.15, 1), alpha: 1).cgColor,
            UIColor(red: c.r*0.55, green: c.g*0.55, blue: c.b*0.55, alpha: 1).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint   = CGPoint(x: 1, y: 1)
        gradient.frame = UIScreen.main.bounds 
        layer.insertSublayer(gradient, at: 0)
 
        let num = UILabel()
        num.font = .monospacedDigitSystemFont(ofSize: 22, weight: .semibold)
        num.textColor = .white
        num.text = card.maskedNumber
        num.adjustsFontSizeToFitWidth = true
 
        let bank = UILabel()
        bank.font = .systemFont(ofSize: 13, weight: .medium)
        bank.textColor = UIColor.white.withAlphaComponent(0.85)
        bank.text = card.bank ?? card.proccessing ?? ""
 
        let holder = UILabel()
        holder.font = .systemFont(ofSize: 12)
        holder.textColor = UIColor.white.withAlphaComponent(0.7)
        holder.text = card.cardHolder ?? "CARD HOLDER"
 
        let expiry = UILabel()
        expiry.font = .systemFont(ofSize: 12)
        expiry.textColor = UIColor.white.withAlphaComponent(0.7)
        expiry.text = card.cardExpire.map { "EXP \($0)" } ?? ""
        expiry.textAlignment = .right
 
        [num, bank, holder, expiry].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
 
        NSLayoutConstraint.activate([
            num.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 4),
            num.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            num.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
 
            bank.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            bank.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
 
            holder.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            holder.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
 
            expiry.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            expiry.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
        ])
 
        DispatchQueue.main.async { gradient.frame = self.bounds }
    }
    required init?(coder: NSCoder) { nil }
 
    override func layoutSubviews() {
        super.layoutSubviews()
        (layer.sublayers?.first as? CAGradientLayer)?.frame = bounds
    }
}
  
private final class InfoRowView: UIView {
    init(icon: String, label: String, value: String) {
        super.init(frame: .zero)
        backgroundColor = .secondarySystemGroupedBackground
 
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 20).isActive = true
 
        let lbl = UILabel()
        lbl.text = label
        lbl.font = .systemFont(ofSize: 13, weight: .medium)
        lbl.textColor = .secondaryLabel
        lbl.setContentHuggingPriority(.defaultHigh, for: .horizontal)
 
        let val = UILabel()
        val.text = value
        val.font = .monospacedDigitSystemFont(ofSize: 14, weight: .regular)
        val.textColor = .label
        val.textAlignment = .right
        val.numberOfLines = 1
        val.adjustsFontSizeToFitWidth = true
 
        let stack = UIStackView(arrangedSubviews: [iconView, lbl, val])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
 
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 50)
        ])
    }
    required init?(coder: NSCoder) { nil }
}
 
