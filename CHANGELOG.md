# Changelog

All notable changes to gdcrest are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

- `GreaterThan`, `LessThan`, `IsBetween` and `IsCloseTo` compare two ints exactly instead of
  as floats, so ints above 2^53 no longer look equal. Int bounds print without a `.0`.
- `ContainsInAnyOrder` searches for a full pairing of items and matchers instead of giving each
  item to the first matcher that accepts it, so a broad matcher listed before a narrow one no
  longer rejects a valid list. Its mismatch names an item or matcher that is really left over.
- Failure messages print vectors, colors, quaternions, rects, planes, AABBs, bases, transforms
  and projections with every digit of each component, the way floats already print, so two close
  values no longer read the same.
- Failure messages name a freed object as `a freed Object` instead of saying `was null`, in
  `IsInstanceOf` and in every matcher that reports a value of the wrong type.

## [0.0.1]

### Added

- `Matcher` and `Report` interfaces.
- `Assertion`, which reports each check through gdUnit4 at the test's own line.
- 26 matchers: `IsEqual`, `IsNot`, `IsSame`, `Anything`, `AllOf`, `AnyOf`, `IsCloseTo`,
  `GreaterThan`, `LessThan`, `IsBetween`, `IsNan`, `StartsWith`, `EndsWith`, `ContainsText`,
  `MatchesRegex`, `IsEmpty`, `HasLength`, `HasItem`, `HasItems`, `Contains`,
  `ContainsInAnyOrder`, `EveryItem`, `HasEntry`, `IsInstanceOf`, `HasFeature` and
  `IsApproximately`.
