import Foundation

/// Synthetic legal descriptions. None describes a real parcel.
enum Fixtures {
    /// Five-sided tract with one commencement (tie) call. Generated from known coordinates;
    /// rounding to whole seconds and hundredths of a foot leaves a few hundredths of misclosure.
    /// Expected area ≈ 162,414 sq ft ≈ 3.7285 acres.
    static let harrowCreek = """
    SYNTHETIC FIXTURE. Not a real parcel.

    Harrow Creek Tract

    Commencing at the northwest corner of Lot 12, Block 4; thence S 12°15'30" E, 85.40 feet to an iron rod set, \
    the POINT OF BEGINNING;
    thence N 05°16'48" E, a distance of 414.13 feet to an iron rod;
    thence North 78 degrees 42 minutes 42 seconds East 268.97 feet along the south line of Mill Road;
    thence S29-58-14E 307.77' to a fence post;
    thence S 40°20'53" W, 302.01 ft. to a concrete monument;
    thence N 83°02'10" W, 262.03 feet to the POINT OF BEGINNING, containing 3.73 acres, more or less.
    """

    /// The same tract with call 3 mistyped (N for S). Single-call typo search must find it.
    static let harrowCreekTypo = harrowCreek.replacingOccurrences(of: "S29-58-14E", with: "N29-58-14E")

    /// 200 × 150 ft rectangle that closes exactly. Area 30,000 sq ft.
    static let rectangle = """
    Beginning at an iron pin; thence N 00°00'00" E 150.00 feet; thence N 90°00'00" E 200.00 feet; \
    thence S 00°00'00" E 150.00 feet; thence S 90°00'00" W 200.00 feet to the point of beginning.
    """
}
