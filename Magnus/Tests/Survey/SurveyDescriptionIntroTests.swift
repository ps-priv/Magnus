import Foundation
import XCTest

@testable import MagnusApplication
@testable import MagnusDomain
@testable import MagnusFeatures

/// Opis z API dev – zwykły tekst z \r\n i emoji.
private let devDescription = "Drodzy, serdecznie dziękujemy za udział w Spotkaniu Cyklicznym BCM'3 w Hotelu Narvil! \r\n\r\nZapraszamy Was do uzupełnienia anonimowej ankiety podsumowującej\r\n- każda Wasza opinia ma dla nas duże znaczenie! \r\n\r\nDziękujemy! 😊"

final class SurveyForEventDecodingTests: XCTestCase {
    private func decode(_ json: String) throws -> SurveyForEvent {
        try JSONDecoder().decode(SurveyForEvent.self, from: Data(json.utf8))
    }

    func test_decode_withDescription() throws {
        let survey = try decode(#"{"survey_status":3,"description":"Drodzy, serdecznie dziękujemy za udział w Spotkaniu Cyklicznym BCM'3 w Hotelu Narvil! \r\n\r\nZapraszamy Was do uzupełnienia anonimowej ankiety podsumowującej\r\n- każda Wasza opinia ma dla nas duże znaczenie! \r\n\r\nDziękujemy! 😊","queries":[{"id":"a","query_no":1,"query_type":2,"query_text":"Jak oceniasz sesję?"}]}"#)
        XCTAssertEqual(survey.description, devDescription)
        XCTAssertEqual(survey.survey_status, .after)
        XCTAssertEqual(survey.queries.count, 1)
    }

    func test_decode_withoutDescription() throws {
        XCTAssertNil(try decode(#"{"survey_status":2,"queries":[]}"#).description)
    }

    func test_decode_nullDescription() throws {
        XCTAssertNil(try decode(#"{"survey_status":2,"description":null,"queries":[]}"#).description)
    }
}

final class HtmlHelperPlainTextTests: XCTestCase {
    @MainActor
    func test_attributedString_plainText_keepsLineBreaksAndEmoji() throws {
        let result = try XCTUnwrap(HtmlHelper.attributedString(
            fromHTML: "A\r\n\r\nB 😊", fontFamily: "Helvetica", fontSize: 16, colorHex: "001423"))
        let text = String(result.characters)
        XCTAssertTrue(text.hasPrefix("A"))
        XCTAssertTrue(text.hasSuffix("B 😊"))
        XCTAssertGreaterThanOrEqual(text.filter(\.isNewline).count, 2, text.debugDescription)
    }

    @MainActor
    func test_attributedString_plainText_isLiteral() throws {
        let result = try XCTUnwrap(HtmlHelper.attributedString(
            fromHTML: "a < b & c", fontFamily: "Helvetica", fontSize: 16, colorHex: "001423"))
        XCTAssertEqual(String(result.characters), "a < b & c")
    }

    func test_plainText_withoutTags_keepsNewlines() {
        XCTAssertEqual(HtmlHelper.plainText(fromHTML: " A\r\n\r\nB \n"), "A\n\nB")
        XCTAssertTrue(HtmlHelper.hasVisibleText(devDescription))
        XCTAssertFalse(HtmlHelper.hasVisibleText(" \r\n "))
    }
}

private final class SurveyServiceStub: SurveyService {
    let survey: SurveyForEvent
    init(survey: SurveyForEvent) { self.survey = survey }
    func getSurveyForEvent(eventId: String) async throws -> SurveyForEvent { survey }
    func getSurveyQueryDetails(queryId: String) async throws -> SurveyQueryDetails { throw URLError(.badURL) }
    func submitAnswers(answers: SurveyAnswer) async throws {}
}

@MainActor
final class EventSurveyViewModelIntroTests: XCTestCase {
    private func makeLoadedSut(status: SurveyStatusEnum, description: String?) async -> EventSurveyViewModel {
        let sut = EventSurveyViewModel(
            eventId: "1",
            surveyService: SurveyServiceStub(survey: SurveyForEvent(survey_status: status, queries: [], description: description)))
        await sut.loadData()
        return sut
    }

    func test_inProgressWithDescription_showsIntroAndStartSurveyButton() async {
        let sut = await makeLoadedSut(status: .in_progress, description: devDescription)
        XCTAssertEqual(sut.introDescription, devDescription)
        XCTAssertEqual(sut.buttonTitle, FeaturesLocalizedStrings.surveyStartWithDescriptionButton)
    }

    func test_inProgressWithoutDescription_keepsDefaultStart() async {
        let sut = await makeLoadedSut(status: .in_progress, description: "  \r\n ")
        XCTAssertNil(sut.introDescription)
        XCTAssertEqual(sut.buttonTitle, FeaturesLocalizedStrings.surveyStartButton)
    }

    func test_inactiveStatusesWithDescription_hideIntro() async {
        for status in [SurveyStatusEnum.before, .after, .completed] {
            let sut = await makeLoadedSut(status: status, description: devDescription)
            XCTAssertNil(sut.introDescription, "\(status)")
            XCTAssertEqual(sut.buttonTitle, FeaturesLocalizedStrings.surveyStartButton, "\(status)")
        }
    }
}
