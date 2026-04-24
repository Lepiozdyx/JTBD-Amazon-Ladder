import SwiftData
import Foundation

@Model
class TaskModel {
    var id = UUID()
    var date = Date()
    
    var mainGoal: String
    
    var actionStepDescription: String
    var actionStepTitle: String
    var didCompleteAction: Bool
    var actionNotes: String?
    var actionRating: Rating
    
    var resultStepDescription: String
    var resultStepTitle: String
    var didCompleteResult: Bool
    var resultNotes: String?
    var resultRating: Rating
    
    var feelingStepDescription: String
    var feelingStepTitle: String
    var didCompleteFeeling: Bool
    var feelingNotes: String?
    var feelingRating: Rating
    
    var impactStepDescription: String
    var impactStepTitle: String
    var didCompleteImpact: Bool
    var impactNotes: String?
    var impactRating: Rating
    
    var didCompleteGoal: Bool
    
    init(id: UUID = UUID(), date: Date = Date(), mainGoal: String, actionStepDescription: String, actionStepTitle: String, didCompleteAction: Bool, actionNotes: String? = nil, actionRating: Rating, resultStepDescription: String, resultStepTitle: String, didCompleteResult: Bool, resultNotes: String? = nil, resultRating: Rating, feelingStepDescription: String, feelingStepTitle: String, didCompleteFeeling: Bool, feelingNotes: String? = nil, feelingRating: Rating, impactStepDescription: String, impactStepTitle: String, didCompleteImpact: Bool, impactNotes: String? = nil, impactRating: Rating, didCompleteGoal: Bool) {
        self.id = id
        self.date = date
        self.mainGoal = mainGoal
        self.actionStepDescription = actionStepDescription
        self.actionStepTitle = actionStepTitle
        self.didCompleteAction = didCompleteAction
        self.actionNotes = actionNotes
        self.actionRating = actionRating
        self.resultStepDescription = resultStepDescription
        self.resultStepTitle = resultStepTitle
        self.didCompleteResult = didCompleteResult
        self.resultNotes = resultNotes
        self.resultRating = resultRating
        self.feelingStepDescription = feelingStepDescription
        self.feelingStepTitle = feelingStepTitle
        self.didCompleteFeeling = didCompleteFeeling
        self.feelingNotes = feelingNotes
        self.feelingRating = feelingRating
        self.impactStepDescription = impactStepDescription
        self.impactStepTitle = impactStepTitle
        self.didCompleteImpact = didCompleteImpact
        self.impactNotes = impactNotes
        self.impactRating = impactRating
        self.didCompleteGoal = didCompleteGoal
    }
}

enum Rating: Int, CaseIterable, Codable {
    case `1` = 1
    case `2` = 2
    case `3` = 3
    case `4` = 4
    case `5` = 5
}
