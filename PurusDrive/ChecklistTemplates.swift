import Foundation

enum ChecklistTemplates {
    /// One template line; kept separate from ChecklistItem so the layout can be read without creating model objects.
    private struct Entry {
        let section: String
        let subsection: String?
        let title: String
        var note: String? = nil
    }

    static func items(for type: VehicleType) -> [ChecklistItem] {
        entries(for: type).map { ChecklistItem(section: $0.section, title: $0.title, state: .notSelected, note: $0.note) }
    }

    /// "section|title" -> subsection header (nil when it repeats the section name) and template position.
    /// Second truck template: Antrittskontrolle from the LKW Lernhilfe (Reader).
    static func antrittskontrolleItems() -> [ChecklistItem] {
        antrittskontrolle().map { ChecklistItem(section: $0.section, title: $0.title, state: .notSelected, note: $0.note) }
    }

    static func layout(for type: VehicleType) -> [String: (subsection: String?, index: Int)] {
        var map: [String: (subsection: String?, index: Int)] = [:]
        let all = entries(for: type) + (type == .truck ? antrittskontrolle() : [])
        for (i, e) in all.enumerated() where map[layoutKey(e.section, e.title)] == nil {
            map[layoutKey(e.section, e.title)] = (e.subsection == e.section ? nil : e.subsection, i)
        }
        return map
    }

    static func layoutKey(_ section: String, _ title: String) -> String { section + "|" + title }

    private static func entries(for type: VehicleType) -> [Entry] {
        switch type {
        case .truck:
            return truck()
        case .car, .van:
            return carVan()
        case .trailer:
            return trailer()
        case .camper:
            return camper()
        case .boat:
            return boat()
        case .motorbike:
            return motorbikeScooter(isScooter: false)
        case .scooter:
            return motorbikeScooter(isScooter: true)
        case .other:
            return other()
        }
    }

    private static func truck() -> [Entry] {
        var items: [Entry] = []
        // FRONT UND MOTORRAUM
        items += section("FRONT UND MOTORRAUM", ["BELEUCHTUNG"])
        items += subsection("FRONT UND MOTORRAUM", "BELEUCHTUNG", [
            "Abblendlicht",
            "Fernlicht",
            "Blinker",
            "Warnblinkanlage",
            "Nebelscheinwerfer",
            "Kennzeichenbeleuchtung",
            "Umrissleuchten",
        ])
        items += section("FRONT UND MOTORRAUM", ["AUSSENEQUIPMENT"])
        items += subsection("FRONT UND MOTORRAUM", "AUSSENEQUIPMENT", [
            "Aussenspiegel",
            "Kennzeichen (sauber!)",
            "Windschutzscheibe",
            "Scheibenwaschanlage",
        ])
        items += section("FRONT UND MOTORRAUM", ["MOTORRAUM"])
        items += subsection("FRONT UND MOTORRAUM", "MOTORRAUM", [
            "Motorhaube/ Motorraum",
            "Kühlflüssigkeit",
            "Ölstand Motor/ Augenfälliger",
            "Öl- oder Kraftstoffverlust",
            "Bremsflüssigkeit",
        ])

        // KONTROLLEN SEITE
        items += section("KONTROLLEN SEITE", ["BELEUCHTUNG"])
        items += subsection("KONTROLLEN SEITE", "BELEUCHTUNG", [
            "Seitliche Rückstrahler",
            "Umrissleuchten",
        ])
        items += section("KONTROLLEN SEITE", ["AUSSENEQUIPMENT"])
        items += subsection("KONTROLLEN SEITE", "AUSSENEQUIPMENT", [
            "Luftfilter",
            "Tank",
            "Anschlüsse/ Batterie",
            "Bordverschlüsse/ Plane",
            "Sattelkupplung",
        ])
        items += section("KONTROLLEN SEITE", ["REIFEN"])
        items += subsection("KONTROLLEN SEITE", "REIFEN", [
            "Felgen / Radschüsseln",
            "Reifenzustand (Schäden)",
            "Profil",
            "Luftdruck",
        ])

        // HINTEN/ LADERAUM
        items += section("HINTEN/ LADERAUM", ["BELEUCHTUNG LADUNG/ SICHERUNG"])
        items += subsection("HINTEN/ LADERAUM", "BELEUCHTUNG LADUNG/ SICHERUNG", [
            "Schlussleuchten",
            "Bremsleuchten",
            "Rückstrahler",
            "Kennzeichenbeleuchtung",
            "Nebelschlussleuchte",
        ])
        items += section("HINTEN/ LADERAUM", ["AUSSENEQUIPMENT"])
        items += subsection("HINTEN/ LADERAUM", "AUSSENEQUIPMENT", [
            "Kennzeichen",
        ])
        items += section("HINTEN/ LADERAUM", ["LADERAUM"])
        items += subsection("HINTEN/ LADERAUM", "LADERAUM", [
            "Ladungssicherung gewährleistet",
            "Ausreichend Spanngurte/ Ketten vorhanden",
            "Zurrmittel/ Antirutschmatten",
            "Befestigung und Sicherung von Wechselaufbauten,Behältern und Containern",
        ])

        items += section("LADUNG", [])
        items += subsection("LADUNG", "LADUNG", [
            "Ladung gesichert",
        ])

        items += section("FAHRERKABINE", [])
        items += subsection("FAHRERKABINE", "FAHRERKABINE", [
            "Kontrolleuchten",
            "Lenkspiel",
            "Kraftstoffvorrat",
            "Signalhorn",
            "Druckmanometer",
            "Bremstest",
            "Rückspiegel",
            "Sitz-/Pedalprüfung",
            "Warnleuchte, Heizung",
            "Bedienelemente",
        ])

        items += section("KONTROLLGERÄT", [])
        items += subsection("KONTROLLGERÄT", "KONTROLLGERÄT", [
            "Ordnungsgemäße Funktion des Kontrollgerätes gewährleistet",
            "Plombierung in Ordnung",
            "Leuchtet die Funktionskontrollleuchte",
            "Ausreichende Anzahl von Ersatzrollen bei Verwendung eines digitalen Kontrollgerätes",
            "Ausreichende Anzahl der richtigen Schaublätter dabei",
            "Tätigkeitsnachweise der vorausgegangen 28 Kalendertage",
        ])

        items += section("AUSRÜSTUNG", [])
        items += subsection("AUSRÜSTUNG", "AUSRÜSTUNG", [
            "Verbandskasten",
            "Warndreieck",
            "Warnweste (griffbereit, DIN-Norm)",
            "Feuerlöscher (falls vorgeschrieben/nötig)",
        ])

        items += section("DOKUMENTE", [])
        items += subsection("DOKUMENTE", "DOKUMENTE", [
            "Führerschein (gültig)",
            "Fahrzeugpapiere",
            "Zulassungsbescheinigung",
            "Frachtpapiere (CMR, Lieferschein, Rechnung)",
            "Ladungspapiere",
        ])

        items += section("ABMESSUNGEN UND GEWICHT", [])

        items += section("ROUTEN- & TRANSPORTPLANUNG", [])
        items += subsection("ROUTEN- & TRANSPORTPLANUNG", "ROUTEN- & TRANSPORTPLANUNG", [
            "Route: Brücken, Tunnel, Durchfahrtsbeschränkungen (Höhe, Breite, Gewicht) prüfen.",
            "Fahrverbote: Sonn- und Feiertagsfahrverbote (z.B. Schweiz) beachten.",
        ])

        items += section("WINTERBETRIEB", [])
        items += subsection("WINTERBETRIEB", "WINTERBETRIEB", [
            "Ordnungsgemäße Bereifung",
            "Schneeketten – Anfahrhilfen",
            "Frostschutz – Kühlflüssigkeit",
            "Frostschutz Scheibenwaschanlage",
            "Frostschutz Scheinwerferwaschanlage",
            "Hilfsmittel zur Enteisung (Eiskratzer, Enteisungsspray)",
            "Decke",
            "Fahrzeug und Planen von Schnee und Eis befreit",
        ])
        return items
    }

    private static func antrittskontrolle() -> [Entry] {
        var items: [Entry] = []
        items += subsection("FAHRTSCHREIBER", "FAHRTSCHREIBER", [
            "Ausfüllen des Einlageblattes und im Gerät einsetzen => Arbeitszeit einstellen",
            "Einlageblätter der letzten 28 Tage mitführen",
            "Genügend Reserve-Einlageblätter mitführen (Digitaler Fahrtenschreiber: 1 Papier-Ersatzrolle)",
        ])
        items += subsection("RUNDGANG UM DEN LASTWAGEN", "RUNDGANG UM DEN LASTWAGEN", [
            "Kontrolle Kabine und Aufbau (keine Beschädigungen der Carrosserie / Fenster und Spiegel / Sauberkeit)",
            "Kontrolle unter dem Fahrzeug (kein Oel / Wasser oder Fremdkörper am Boden)",
            "Kontrolle Flüssigkeiten (Bordcomputer) (Oel / Kühlerwasser / Scheibenwischwasser / Batteriesäure / Dieseloel / Ad-Blue)",
            "Kontrolle Keilriemen (Spannung)",
            "Kontrolle Sicherungen (Defekt)",
            "Kontrolle der Beleuchtung (Beschädigung, Sauberkeit und Funktion aller Leuchten)",
            "Kontrolle aller Rückstrahler (Beschädigung und Sauberkeit)",
            "Kontrolle Bereifung (Luftdruck / Profil / Steine, auch Zwillingsrad / Beschädigungen / Sitz der Radmuttern)",
            "Kontrolle in den Wintermonaten (kein Schnee oder Eis auf dem Lastwagen)",
            "Kontrolle Ladung (richtige Ladung / Ladungsverteilung (20%/25%) / Ladungssicherung (50%/80%/100%))",
            "Kontrolle Heizung / Klimaanlage / Standheizung (Funktion)",
        ])
        items += subsection("SICHERHEITSAUSRÜSTUNG UND BORDWERKZEUG", "SICHERHEITSAUSRÜSTUNG UND BORDWERKZEUG", [
            "Feuerlöscher (6 Kilogramm / Plombierung / Kontroll-Plakette Prüfung)",
            "Keil (Zustand)",
            "Pannendreieck (Zustand)",
            "Notleuchte (Batterien und Funktion)",
            "Warnwesten (Zustand)",
            "Apotheke (Verfalldatum kontrollieren)",
            "Lampenset / Ersatzsicherungen (Kontrolle)",
            "Reserverad (Kontrolle Luft und Zustand)",
            "Bordwerkzeug (alle Werkzeuge vorhanden / Wagenheber / Radmutterschlüssel / Kantholz)",
        ])
        items += subsection("AUSWEISE UND PAPIERE", "AUSWEISE UND PAPIERE", [
            "Führerausweis",
            "Fahrzeugausweis",
            "Fahrerkarte",
            "Fähigkeitsausweis",
            "Abgastest (2 Jahre)",
            "Prüfbericht Tachograph (2 Jahre)",
            "Prüfbericht Geschwindigkeitsbegrenzer (2 Jahre)",
            "Eventuell Lizenz / Grüne Versicherungskarte / Lieferpapiere / Zollformalitäten",
        ])
        items += subsection("BREMSTEST", "BREMSTEST", [
            "Kontrolle Bremskreise (Luft bis max. ergänzen)",
            "Kontrolle Bremswirkung (mit LW anfahren und zuerst dosiert bremsen, dann Vollbremsung)",
        ])
        return items
    }

    private static func carVan() -> [Entry] {
        var items: [Entry] = []
        // FRONT UND MOTORRAUM (AUSSENEQUIPMENT moved here to match Truck)
        items += section("FRONT UND MOTORRAUM", ["BELEUCHTUNG", "AUSSENEQUIPMENT"])
        items += subsection("FRONT UND MOTORRAUM", "BELEUCHTUNG", [
            "Abblendlicht",
            "Fernlicht",
            "Blinker",
            "Warnblinkanlage",
            "Nebelscheinwerfer",
            "Kennzeichenbeleuchtung",
        ])
        items += subsection("FRONT UND MOTORRAUM", "AUSSENEQUIPMENT", [
            "Aussenspiegel",
            "Kennzeichen (sauber!)",
            "Windschutzscheibe",
            "Scheibenwaschanlage",
        ])

        // KONTROLLEN SEITE
        items += section("KONTROLLEN SEITE", ["REIFEN"])
        items += subsection("KONTROLLEN SEITE", "REIFEN", [
            "Felgen / Radschüsseln",
            "Reifenzustand (Schäden)",
            "Profil",
            "Luftdruck",
        ])

        // HINTEN/ LADERAUM
        items += section("HINTEN/ LADERAUM", ["BELEUCHTUNG"])
        items += subsection("HINTEN/ LADERAUM", "BELEUCHTUNG", [
            "Schlussleuchten",
            "Bremsleuchten",
            "Rückstrahler",
            "Kennzeichenbeleuchtung",
            "Nebelschlussleuchte",
        ])

        items += section("AUSRÜSTUNG", [])
        items += subsection("AUSRÜSTUNG", "AUSRÜSTUNG", [
            "Verbandskasten",
            "Warndreieck",
            "Warnweste (griffbereit, DIN-Norm)",
            "Feuerlöscher (falls vorgeschrieben/nötig)",
        ])

        items += section("DOKUMENTE", [])
        items += subsection("DOKUMENTE", "DOKUMENTE", [
            "Führerschein (gültig)",
            "Fahrzeugpapiere",
            "Zulassungsbescheinigung",
            "Ladungspapiere",
        ])

        items += section("ABMESSUNGEN UND GEWICHT", [])
        return items
    }

    private static func trailer() -> [Entry] {
        var items: [Entry] = []
        items += section("KONTROLLEN SEITE", ["BELEUCHTUNG"])
        items += subsection("KONTROLLEN SEITE", "BELEUCHTUNG", [
            "Seitliche Rückstrahler",
            "Umrissleuchten",
        ])

        items += section("AUSSENEQUIPMENT", [])
        items += subsection("AUSSENEQUIPMENT", "AUSSENEQUIPMENT", [
            "Kupplung",
        ])

        items += section("REIFEN", [])
        items += subsection("REIFEN", "REIFEN", [
            "Felgen / Radschüsseln",
            "Reifenzustand (Schäden)",
            "Profil",
            "Luftdruck",
        ])

        items += section("HINTEN/ LADERAUM", ["BELEUCHTUNG LADUNG/ SICHERUNG"])
        items += subsection("HINTEN/ LADERAUM", "BELEUCHTUNG LADUNG/ SICHERUNG", [
            "Schlussleuchten",
            "Bremsleuchten",
            "Rückstrahler",
            "Kennzeichenbeleuchtung",
            "Nebelschlussleuchte",
        ])

        items += section("AUSSENEQUIPMENT (HINTEN)", [])
        items += subsection("AUSSENEQUIPMENT (HINTEN)", "AUSSENEQUIPMENT (HINTEN)", [
            "Kennzeichen",
        ])

        items += section("LADERAUM", [])
        items += subsection("LADERAUM", "LADERAUM", [
            "Ladungssicherung gewährleistet",
            "Ausreichend Spanngurte/ Ketten vorhanden",
            "Zurrmittel/ Antirutschmatten",
            "Befestigung und Sicherung von Wechselaufbauten,Behältern und Containern",
        ])

        items += section("LADUNG", [])
        items += subsection("LADUNG", "LADUNG", [
            "Ladung gesichert",
        ])

        items += section("DOKUMENTE", [])
        items += subsection("DOKUMENTE", "DOKUMENTE", [
            "Fahrzeugpapiere",
        ])

        items += section("ABMESSUNGEN UND GEWICHT", [])
        return items
    }

    // 1) OTHER: same as Car/Van + ANDERES section with ANDERS item + note field
    private static func other() -> [Entry] {
        var items = carVan()
        items += section("ANDERES", [])
        items.append(Entry(section: "ANDERES", subsection: nil, title: "ANDERS", note: ""))
        return items
    }

    // 2) CAMPER: same as Car/Van + CAMPING section + extra items in LADERAUM
    private static func camper() -> [Entry] {
        var items = carVan()

        items += section("CAMPING", ["ESSENTIALS"])
        items += subsection("CAMPING", "ESSENTIALS", [
            "Wasser",
            "Strom",
            "Gas",
            "Ausrüstung",
        ])

        // Add to HINTEN/ LADERAUM: LADERAUM items
        items += section("HINTEN/ LADERAUM", ["LADERAUM"])
        items += subsection("HINTEN/ LADERAUM", "LADERAUM", [
            "Schränke gesichert",
            "Gegenstände gesichert",
        ])

        return items
    }

    // 3) BOAT
    private static func boat() -> [Entry] {
        var items: [Entry] = []

        items += section("BOOT", [])
        items += subsection("BOOT", "BOOT", [
            "Rumpf",
            "Ruder",
            "Motor",
            "Batterie",
            "Navigation",
            "Leinen",
            "Anker",
        ])

        items += section("AUSRÜSTUNG", [])
        items += subsection("AUSRÜSTUNG", "AUSRÜSTUNG", [
            "Verbandskasten",
            "Warndreieck",
            "Warnweste (griffbereit, DIN-Norm)",
            "Feuerlöscher (falls vorgeschrieben/nötig)",
            "Persönliche Schwimmwesten",
            "Signalgeräte / Notsignal",
        ])

        items += section("DOKUMENTE", [])
        items += subsection("DOKUMENTE", "DOKUMENTE", [
            "Führerschein (gültig)",
            "Fahrzeugpapiere",
            "Zulassungsbescheinigung",
        ])

        items += section("ROUTEN- & TRANSPORTPLANUNG", [])
        items += subsection("ROUTEN- & TRANSPORTPLANUNG", "ROUTEN- & TRANSPORTPLANUNG", [
            "Wetterbedingungen",
            "Route (Wasserwege, Schleussen)",
        ])

        return items
    }

    // 4) MOTORBIKE & SCOOTER: Car/Van without scheibenwaschanlage, Feuerlöscher, Ladungspapiere, Abmessungen und Gewicht
    private static func motorbikeScooter(isScooter: Bool) -> [Entry] {
        var items: [Entry] = []

        items += section("FRONT UND MOTORRAUM", ["BELEUCHTUNG", "AUSSENEQUIPMENT"])
        items += subsection("FRONT UND MOTORRAUM", "BELEUCHTUNG", [
            "Abblendlicht",
            "Fernlicht",
            "Blinker",
            "Warnblinkanlage",
            "Nebelscheinwerfer",
            "Kennzeichenbeleuchtung",
        ])
        items += subsection("FRONT UND MOTORRAUM", "AUSSENEQUIPMENT", [
            "Aussenspiegel",
            "Kennzeichen (sauber!)",
            "Windschutzscheibe",
        ])

        items += section("KONTROLLEN SEITE", ["REIFEN"])
        items += subsection("KONTROLLEN SEITE", "REIFEN", [
            "Felgen / Radschüsseln",
            "Reifenzustand (Schäden)",
            "Profil",
            "Luftdruck",
        ])

        items += section("HINTEN/ LADERAUM", ["BELEUCHTUNG"])
        items += subsection("HINTEN/ LADERAUM", "BELEUCHTUNG", [
            "Schlussleuchten",
            "Bremsleuchten",
            "Rückstrahler",
            "Kennzeichenbeleuchtung",
            "Nebelschlussleuchte",
        ])

        items += section("AUSRÜSTUNG", [])
        items += subsection("AUSRÜSTUNG", "AUSRÜSTUNG", [
            "Verbandskasten",
            "Warndreieck",
            "Warnweste (griffbereit, DIN-Norm)",
        ])

        items += section("DOKUMENTE", [])
        items += subsection("DOKUMENTE", "DOKUMENTE", [
            "Führerschein (gültig)",
            "Fahrzeugpapiere",
            "Zulassungsbescheinigung",
        ])

        _ = isScooter
        return items
    }

    static func sectionOrder(for type: VehicleType) -> [String] {
        switch type {
        case .truck:
            return [
                "FRONT UND MOTORRAUM",
                "KONTROLLEN SEITE",
                "HINTEN/ LADERAUM",
                "AUSRÜSTUNG",
                "FAHRERKABINE",
                "KONTROLLGERÄT",
                "LADUNG",
                "DOKUMENTE",
                "ABMESSUNGEN UND GEWICHT",
                "ROUTEN- & TRANSPORTPLANUNG",
                "WINTERBETRIEB",
                "FAHRTSCHREIBER",
                "RUNDGANG UM DEN LASTWAGEN",
                "SICHERHEITSAUSRÜSTUNG UND BORDWERKZEUG",
                "AUSWEISE UND PAPIERE",
                "BREMSTEST",
            ]
        case .car, .van:
            return [
                "FRONT UND MOTORRAUM",
                "KONTROLLEN SEITE",
                "HINTEN/ LADERAUM",
                "AUSRÜSTUNG",
                "DOKUMENTE",
                "ABMESSUNGEN UND GEWICHT",
            ]
        case .camper:
            return [
                "FRONT UND MOTORRAUM",
                "KONTROLLEN SEITE",
                "HINTEN/ LADERAUM",
                "CAMPING",
                "AUSRÜSTUNG",
                "DOKUMENTE",
                "ABMESSUNGEN UND GEWICHT",
            ]
        case .trailer:
            return [
                "KONTROLLEN SEITE",
                "AUSSENEQUIPMENT",
                "REIFEN",
                "HINTEN/ LADERAUM",
                "AUSSENEQUIPMENT (HINTEN)",
                "LADERAUM",
                "LADUNG",
                "DOKUMENTE",
                "ABMESSUNGEN UND GEWICHT",
            ]
        case .boat:
            return [
                "BOOT",
                "AUSRÜSTUNG",
                "DOKUMENTE",
                "ROUTEN- & TRANSPORTPLANUNG",
            ]
        case .motorbike, .scooter:
            return [
                "FRONT UND MOTORRAUM",
                "KONTROLLEN SEITE",
                "HINTEN/ LADERAUM",
                "AUSRÜSTUNG",
                "DOKUMENTE",
            ]
        case .other:
            return [
                "FRONT UND MOTORRAUM",
                "KONTROLLEN SEITE",
                "HINTEN/ LADERAUM",
                "AUSRÜSTUNG",
                "DOKUMENTE",
                "ABMESSUNGEN UND GEWICHT",
                "ANDERES",
            ]
        }
    }

    // Helpers to create items for sections and subsections
    private static func section(_ name: String, _ subsections: [String]) -> [Entry] {
        // Do not create placeholder items for headers/subheaders.
        // Section/subsection presentation is handled in the UI.
        return []
    }

    private static func subsection(_ section: String, _ name: String, _ titles: [String]) -> [Entry] {
        titles.map { Entry(section: section, subsection: name, title: $0) }
    }
}
