import MagnusApplication
import MagnusDomain
import SwiftUI

struct EventSurveyStart: View {

    @EnvironmentObject var navigationManager: NavigationManager
    @State private var surveyStatus: SurveyStatusEnum
    /// Wstęp z API – gdy ustawiony, zastępuje domyślną treść aktywnej ankiety.
    let introDescription: String?

    init(surveyStatus: SurveyStatusEnum, introDescription: String? = nil) {
        _surveyStatus = State(initialValue: surveyStatus)
        self.introDescription = introDescription
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            if surveyStatus == .in_progress, let introDescription {
                HtmlDescriptionView(html: introDescription)
            }
            else if surveyStatus == .in_progress {
            Text(LocalizedStrings.surveyStartTitle)
                .font(.novoNordiskSectionTitle)
                .fontWeight(.bold)
                .foregroundColor(Color.novoNordiskBlue)
                .padding(.bottom, 10)

            Text(LocalizedStrings.surveyStartDescription)
                .font(.novoNordiskBody)
                .foregroundColor(Color.novoNordiskTextGrey)
                .padding(.bottom, 10)

            Text(LocalizedStrings.surveyTimeInfo)
                .font(.novoNordiskBody)
                .foregroundColor(Color.novoNordiskTextGrey)

            Text(LocalizedStrings.surveyTime)
                .font(.novoNordiskSectionTitle)
                .fontWeight(.bold)
                .foregroundColor(Color.novoNordiskBlue)
            } 
            else if surveyStatus == .before {
                EventSurveyBefore()
            } 
            else if surveyStatus == .completed {
                EventSurveyAlreadyCompleted()
            }
            else {
                EventSurveyAfter()
            }
        }
    }
}

// MARK: - Podglądy

private enum SurveyDescriptionPreviewData {
    /// Opis z API dev (zwykły tekst z \r\n i emoji).
    static let plainText = "Drodzy, serdecznie dziękujemy za udział w Spotkaniu Cyklicznym BCM'3 w Hotelu Narvil! \r\n\r\nZapraszamy Was do uzupełnienia anonimowej ankiety podsumowującej\r\n- każda Wasza opinia ma dla nas duże znaczenie! \r\n\r\nDziękujemy! 😊"

    /// Opis z dev w wersji HTML (`<b>`, `<br/>`).
    static let devHtml = "<b>Drodzy</b>, serdecznie dziękujemy za udział w Spotkaniu Cyklicznym BCM'3 w Hotelu Narvil! <br/><br/>Zapraszamy Was do uzupełnienia anonimowej ankiety podsumowującej<br/>- każda Wasza opinia ma dla nas duże znaczenie! <br/>Dziękujemy! 😊"

    static let html = """
    <p>Dziękujemy za udział w <b>konferencji</b>!</p>
    <ul>
      <li>ankieta jest <i>anonimowa</i>,</li>
      <li>zajmie około <strong>2 minut</strong>.</li>
    </ul>
    <p>Program: <a href="https://pro.novonordisk.pl">pro.novonordisk.pl</a></p>
    """
}

/// Karta ankiety jak w `EventSurveyView` (tytuł, treść, przycisk).
private struct SurveyStartPreviewCard: View {
    let introDescription: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(LocalizedStrings.eventSurveyScreenTitle)
                .font(.novoNordiskSectionTitle)
                .fontWeight(.bold)
                .foregroundColor(Color.novoNordiskBlue)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.novoNordiskLighGreyForPanelBackground)

            VStack(alignment: .leading) {
                ScrollView {
                    EventSurveyStart(surveyStatus: .in_progress, introDescription: introDescription)
                }
                Spacer()
                NovoNordiskButton(
                    title: introDescription == nil ? "OK, zaczynamy" : "Rozpocznij ankietę",
                    style: .primary
                ) {}
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Color.white)
        .cornerRadius(25)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.novoNordiskBackgroundGrey)
    }
}

#Preview("Opis – tekst") {
    SurveyStartPreviewCard(introDescription: SurveyDescriptionPreviewData.plainText)
}

#Preview("Opis – HTML z dev") {
    SurveyStartPreviewCard(introDescription: SurveyDescriptionPreviewData.devHtml)
}

#Preview("Opis – HTML") {
    SurveyStartPreviewCard(introDescription: SurveyDescriptionPreviewData.html)
}

#Preview("Bez opisu") {
    SurveyStartPreviewCard(introDescription: nil)
}

#Preview("Nieaktywna") {
    VStack(alignment: .leading) {
        EventSurveyStart(surveyStatus: .before)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.novoNordiskBackgroundGrey)
}
