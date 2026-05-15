//
//  UBank.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


enum UBank: String, CaseIterable {
    
    case ipotekaBank
    case uzsanoatqurilishBank
    case agrobank
    case asakaBank
    case biznesniRivojlantirishBanki
    case xalqBanki
    case asiaAllianceBank
    case kapitalbank
    case milliyBank
    case mkBank
    case garantBank
    case turonbank
    case hamkorbank
    case ipakYuliBank
    case trastbank
    case aloqabank
    case kdbBank
    case universalBank
    case octobank
    case davrBank
    case infinBank
    case orientFinansBank
    case ziraatBank
    case eronSoderotBank
    case avoBank
    case madadInvestBank
    case poytaxtBank
    case tengeBank
    case tbcBank
    case anorbank
    case uzumBank
    case smartBank
    case apexBank
    case hayotBank
    case yangiBank
    
    var title: String {
        switch self {
        case .ipotekaBank:
            return "Ipoteka Bank"
        case .uzsanoatqurilishBank:
            return "O'zsanoatqurilishbank"
        case .agrobank:
            return "Agrobank"
        case .asakaBank:
            return "Asakabank"
        case .biznesniRivojlantirishBanki:
            return "Biznesni Rivojlantirish Banki"
        case .xalqBanki:
            return "Xalq Banki"
        case .asiaAllianceBank:
            return "Asia Alliance Bank"
        case .kapitalbank:
            return "Kapitalbank"
        case .milliyBank:
            return "O'zmilliybank"
        case .mkBank:
            return "MKBank"
        case .garantBank:
            return "Garant Bank"
        case .turonbank:
            return "Turonbank"
        case .hamkorbank:
            return "Hamkorbank"
        case .ipakYuliBank:
            return "Ipak Yo'li Bank"
        case .trastbank:
            return "Trastbank"
        case .aloqabank:
            return "Aloqabank"
        case .kdbBank:
            return "KDB Bank"
        case .universalBank:
            return "Universal Bank"
        case .octobank:
            return "Octobank"
        case .davrBank:
            return "Davr Bank"
        case .infinBank:
            return "InfinBank"
        case .orientFinansBank:
            return "Orient Finans Bank"
        case .ziraatBank:
            return "Ziraat Bank Uzbekistan"
        case .eronSoderotBank:
            return "Eron Soderot Bank"
        case .avoBank:
            return "AVO Bank"
        case .madadInvestBank:
            return "Madad Invest Bank"
        case .poytaxtBank:
            return "Poytaxt Bank"
        case .tengeBank:
            return "Tenge Bank"
        case .tbcBank:
            return "TBC Bank"
        case .anorbank:
            return "Anorbank"
        case .uzumBank:
            return "Uzum Bank"
        case .smartBank:
            return "Smart Bank"
        case .apexBank:
            return "Apex Bank"
        case .hayotBank:
            return "Hayot Bank"
        case .yangiBank:
            return "Yangi Bank"
        }
    }
}
