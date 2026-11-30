public struct SurveyForEvent : Hashable, Decodable, Encodable {
    public let survey_status: SurveyStatusEnum?
    public let queries: [SurveyQuery]
    /// Wstęp do ankiety (zwykły tekst lub HTML), opcjonalny.
    public let description: String?

    public init(survey_status: SurveyStatusEnum? = .before, queries: [SurveyQuery] = [], description: String? = nil) {
        self.survey_status = survey_status
        self.queries = queries
        self.description = description
    }
}
