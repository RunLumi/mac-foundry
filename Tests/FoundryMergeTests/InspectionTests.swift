import Testing
import Foundation
import PDFKit
import FoundryCore
@testable import FoundryMerge

@Test func pdfKitTemplatePersistsAndInspects() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    #expect(template.pageCount == 2)
    #expect(template.fields.map(\.name) == ["First Name", "Last Name", "Office Use", "Member", "Plan", "Contact", "Amount"])
    let byName = Dictionary(uniqueKeysWithValues: template.fields.map { ($0.name, $0) })
    #expect(byName["First Name"]?.kind == .text && byName["First Name"]?.pages == [1])
    #expect(byName["Amount"]?.maxLength == 8 && byName["Amount"]?.pages == [2])
    #expect(byName["Office Use"]?.isReadOnly == true && byName["Office Use"]?.isFillable == false)
    #expect(byName["Member"]?.kind == .checkbox && byName["Member"]?.onState == "Yes")
    #expect(byName["Plan"]?.kind == .choice && byName["Plan"]?.options == ["Basic", "Pro", "Team"])
    #expect(byName["Contact"]?.kind == .radio && byName["Contact"]?.options == ["Email", "Phone"])
    #expect(byName["Contact"]?.widgetCount == 2)
    #expect(template.fillableFields.count == 6)
    #expect(template.scripts == FormScripts())
}

@Test func specStyleAcroFormGroupsRadioKids() throws {
    let template = try TemplateInspector.inspect(RawAcroForm.data())
    let byName = Dictionary(uniqueKeysWithValues: template.fields.map { ($0.name, $0) })
    #expect(byName["Pay"]?.kind == .radio && byName["Pay"]?.options == ["Card", "Cash"] && byName["Pay"]?.widgetCount == 2)
    #expect(byName["Member"]?.onState == "Ja")
    #expect(byName["Last Name"]?.maxLength == 6)
    // PDFKit reports the display text of an export/display pair; the export value "P" is not exposed.
    #expect(byName["Plan"]?.options == ["Basic", "Pro"])
    #expect(byName["Member"]?.keepsStateWhenEditable == false && byName["Pay"]?.keepsStateWhenEditable == false)
}

@Test func detectsScriptsWithoutRunningThem() throws {
    let template = try TemplateInspector.inspect(RawAcroForm.data(calculated: true))
    #expect(template.scripts.hasCalculationOrder)
    #expect(template.scripts.fieldsWithActions == 1)
}

@Test func rejectsUnusableTemplates() throws {
    #expect(throws: TemplateError.unreadable) { try TemplateInspector.inspect(Data("not a pdf".utf8)) }
    #expect(throws: TemplateError.noFields) { try TemplateInspector.inspect(try SyntheticForms.labelledPages()) }
    #expect(throws: TemplateError.xfaOnly) { try TemplateInspector.inspect(RawAcroForm.data(xfa: true, widgets: false)) }
    #expect(throws: TemplateError.xfaHybrid) { try TemplateInspector.inspect(RawAcroForm.data(xfa: true)) }
    let source = try #require(PDFDocument(data: try SyntheticForms.templateData()))
    let locked = try #require(source.dataRepresentation(options: [PDFDocumentWriteOption.userPasswordOption: "synthetic",
                                                                     PDFDocumentWriteOption.ownerPasswordOption: "owner"]))
    #expect(throws: TemplateError.locked) { try TemplateInspector.inspect(locked) }
    let restricted = try #require(source.dataRepresentation(options: [PDFDocumentWriteOption.ownerPasswordOption: "owner"]))
    #expect(throws: TemplateError.encrypted) { try TemplateInspector.inspect(restricted) }
}

@Test func rejectsTemplatesOverThePageLimit() throws {
    let doc = try #require(PDFDocument(data: try SyntheticForms.templateData()))
    let blank = try #require(doc.page(at: 1))
    for _ in 0..<(FormTemplate.maxPages - 1) {
        guard let copy = blank.copy() as? PDFPage else { break }
        doc.insert(copy, at: doc.pageCount)
    }
    #expect(doc.pageCount == FormTemplate.maxPages + 1)
    let data = try #require(doc.dataRepresentation())
    #expect(throws: TemplateError.tooManyPages(FormTemplate.maxPages + 1)) { try TemplateInspector.inspect(data) }
}

@Test func autoMapsByNormalisedNameAndAcceptsOverrides() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let auto = FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers)
    #expect(auto.assignments == ["First Name": "first_name", "Last Name": "LAST NAME", "Amount": "Amount",
                                 "Member": "member", "Plan": "Plan", "Contact": "contact"])
    #expect(auto.isAutomatic("Plan") && auto.column(for: "Office Use") == nil)
    let manual = auto.assigning("Notes", to: "Last Name").assigning(nil, to: "Amount")
    #expect(manual.column(for: "Last Name") == "Notes" && !manual.isAutomatic("Last Name"))
    #expect(manual.column(for: "Amount") == nil && !manual.isAutomatic("Amount"))
    #expect(auto.column(for: "Last Name") == "LAST NAME") // the original is unchanged
    #expect(FieldMapping.shortName("form1[0].Page1[0].FirstName[0]") == "FirstName")
    let hierarchical = FieldMapping.automatic(fields: [FormField(name: "form1[0].Page1[0].First_Name[0]", kind: .text, pages: [1])],
                                              headers: ["First Name"])
    #expect(hierarchical.column(for: "form1[0].Page1[0].First_Name[0]") == "First Name")
}

@Test func reportsUnmappedFieldsAndUnusedColumns() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let mapping = FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers).assigning(nil, to: "Amount")
    let plan = MergePlan(template: template, table: SyntheticForms.table(SyntheticForms.people), mapping: mapping,
                         settings: MergeSettings(flatten: true, namePattern: "{Last Name}"))
    let report = plan.validate()
    #expect(report.unmappedFields == ["Amount"])
    #expect(report.unusedColumns == ["Amount", "Notes"])
    #expect(report.canMerge)
}

@Test func validationFindsRowAndMappingProblems() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let rows = [
        ["Ada", "Lovelace", "120.50", "maybe", "Gold", "Email", ""],      // bad checkbox, bad choice
        ["Alan", "Turing", "123456789", "yes", "Pro", "Fax", ""],         // text too long, bad radio
        ["Grace", "Hopper", "5", "TRUE", "team", "phone", ""],            // fine (case-insensitive)
    ]
    let mapping = FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers)
        .assigning("Missing Column", to: "First Name")
    let plan = MergePlan(template: template, table: SyntheticForms.table(rows), mapping: mapping,
                         settings: MergeSettings(flatten: true, namePattern: "{Surname}"))
    let report = plan.validate()
    #expect(!report.canMerge)
    #expect(report.rowsWithErrors == [1, 2])
    #expect(report.rowIssues[1]?.map(\.field) == ["Member", "Plan"])
    #expect(report.rowIssues[2]?.map(\.field) == ["Contact", "Amount"])
    #expect(report.rowIssues[2]?.last?.message.contains("at most 8") == true)
    #expect(report.planErrors.contains { $0.field == "First Name" && $0.message.contains("Missing Column") })
    #expect(report.planErrors.contains { $0.message.contains("{Surname}") })
    #expect(plan.resolve(row: 3).values["Plan"] == .choice("Team"))
    #expect(plan.resolve(row: 3).values["Contact"] == .radio("Phone"))
    // Excluding bad rows and fixing the mapping and pattern clears every error.
    let fixed = MergePlan(template: template, table: plan.table, mapping: mapping.assigning("first_name", to: "First Name"),
                          excludedRows: Set(report.rowsWithErrors), settings: MergeSettings(flatten: true, namePattern: "{Last Name}"))
    #expect(fixed.validate().canMerge && fixed.includedRows == [3])
}

@Test func editableOutputRefusesButtonsPDFKitCannotKeep() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let mapping = FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers)
    let editable = MergePlan(template: template, table: SyntheticForms.table(SyntheticForms.people), mapping: mapping)
    let report = editable.validate()
    #expect(report.planErrors.map(\.field) == ["Contact"]) // "Member" has on-state Yes and round-trips
    let flattened = MergePlan(template: template, table: editable.table, mapping: mapping, settings: MergeSettings(flatten: true))
    #expect(flattened.validate().canMerge)
}

@Test func rowLimitIsEnforced() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let rows = Array(repeating: SyntheticForms.people[0], count: MergePlan.maxRows + 1)
    let plan = MergePlan(template: template, table: SyntheticForms.table(rows),
                         mapping: FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers),
                         settings: MergeSettings(flatten: true))
    #expect(plan.validate().planErrors.contains { $0.message.contains("5000") })
}

@Test func sanitisesFileNames() {
    #expect(FileNaming.sanitize("Smith/Jones: 2026") == "Smith-Jones- 2026")
    #expect(FileNaming.sanitize("..hidden") == "hidden")
    #expect(FileNaming.sanitize("  .a\u{0}b\tc\nd  ") == "a b c d")
    #expect(FileNaming.sanitize("report.PDF") == "report")
    #expect(FileNaming.sanitize("\u{7}\u{1F}") == "")
    #expect(FileNaming.sanitize("Nguyễn Thị Hồng") == "Nguyễn Thị Hồng")
    #expect(FileNaming.sanitize(String(repeating: "x", count: 500)).count == FileNaming.maxCharacters)
    #expect(FileNaming.sanitize(String(repeating: "ễ", count: 500)).utf8.count <= 200)
}

@Test func deduplicatesNamesIgnoringCase() {
    #expect(FileNaming.uniqued(["A", "a", "A", "B", "A (2)"]) == ["A", "a (2)", "A (3)", "B", "A (2) (2)"])
}

@Test func namePatternRendersAndPreviews() throws {
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let pattern = NamePattern("{Last Name} - {first name} ({row})")
    #expect(pattern.unknownColumns(in: SyntheticForms.headers).isEmpty)
    #expect(pattern.render(row: 2, values: SyntheticForms.people[1], headers: SyntheticForms.headers) == "Turing - Alan (2)")
    #expect(NamePattern("{Nope} x").unknownColumns(in: SyntheticForms.headers) == ["Nope"])
    #expect(NamePattern("open { brace").parts == [.literal("open { brace")])
    let rows = [["Ada", "Lovelace"] + Array(repeating: "", count: 5), ["Ada", "lovelace"] + Array(repeating: "", count: 5),
                ["", "/:"] + Array(repeating: "", count: 5)]
    let plan = MergePlan(template: template, table: SyntheticForms.table(rows), mapping: FieldMapping(),
                         settings: MergeSettings(namePattern: "{LAST NAME}"))
    #expect(plan.previewFileNames(3) == ["Lovelace.pdf", "lovelace (2).pdf", "--.pdf"])
    let empty = MergePlan(template: template, table: SyntheticForms.table([rows[0], ["", ""] + Array(repeating: "", count: 5)]),
                          mapping: FieldMapping(), settings: MergeSettings(namePattern: "{first_name}"))
    #expect(empty.previewFileNames(3) == ["Ada.pdf", "Row 2.pdf"])
}

@Test func checkboxValuesFollowTheDocumentedList() {
    let box = FormField(name: "Member", kind: .checkbox, pages: [1], onState: "Ja")
    for value in ["yes", "TRUE", "1", "x", "On", "ja"] {
        #expect((try? ValueResolver.resolve(value, for: box).get()) == .checkbox(true))
    }
    for value in ["no", "False", "0", "off", "", "  "] {
        #expect((try? ValueResolver.resolve(value, for: box).get()) == .checkbox(false))
    }
    #expect((try? ValueResolver.resolve("maybe", for: box).get()) == nil)
}
