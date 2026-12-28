CREATE TABLE "__EFMigrationsLock" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK___EFMigrationsLock" PRIMARY KEY,
    "Timestamp" TEXT NOT NULL
);
CREATE TABLE "__EFMigrationsHistory" (
    "MigrationId" TEXT NOT NULL CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY,
    "ProductVersion" TEXT NOT NULL
);
CREATE TABLE "AspNetRoles" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AspNetRoles" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "ConcurrencyStamp" TEXT NULL
);
CREATE TABLE "AspNetUserClaims" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AspNetUserClaims" PRIMARY KEY AUTOINCREMENT,
    "UserId" INTEGER NOT NULL,
    "ClaimType" TEXT NULL,
    "ClaimValue" TEXT NULL,
    CONSTRAINT "FK_AspNetUserClaims_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AspNetUserLogins" (
    "LoginProvider" TEXT NOT NULL,
    "ProviderKey" TEXT NOT NULL,
    "ProviderDisplayName" TEXT NULL,
    "UserId" INTEGER NOT NULL,
    CONSTRAINT "PK_AspNetUserLogins" PRIMARY KEY ("LoginProvider", "ProviderKey"),
    CONSTRAINT "FK_AspNetUserLogins_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AspNetUserTokens" (
    "UserId" INTEGER NOT NULL,
    "LoginProvider" TEXT NOT NULL,
    "Name" TEXT NOT NULL,
    "Value" TEXT NULL,
    CONSTRAINT "PK_AspNetUserTokens" PRIMARY KEY ("UserId", "LoginProvider", "Name"),
    CONSTRAINT "FK_AspNetUserTokens_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AspNetRoleClaims" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AspNetRoleClaims" PRIMARY KEY AUTOINCREMENT,
    "RoleId" INTEGER NOT NULL,
    "ClaimType" TEXT NULL,
    "ClaimValue" TEXT NULL,
    CONSTRAINT "FK_AspNetRoleClaims_AspNetRoles_RoleId" FOREIGN KEY ("RoleId") REFERENCES "AspNetRoles" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AspNetUserRoles" (
    "UserId" INTEGER NOT NULL,
    "RoleId" INTEGER NOT NULL,
    CONSTRAINT "PK_AspNetUserRoles" PRIMARY KEY ("UserId", "RoleId"),
    CONSTRAINT "FK_AspNetUserRoles_AspNetRoles_RoleId" FOREIGN KEY ("RoleId") REFERENCES "AspNetRoles" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AspNetUserRoles_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserLibrary" (
    "AppUsersId" INTEGER NOT NULL,
    "LibrariesId" INTEGER NOT NULL,
    CONSTRAINT "PK_AppUserLibrary" PRIMARY KEY ("AppUsersId", "LibrariesId"),
    CONSTRAINT "FK_AppUserLibrary_AspNetUsers_AppUsersId" FOREIGN KEY ("AppUsersId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserLibrary_Library_LibrariesId" FOREIGN KEY ("LibrariesId") REFERENCES "Library" ("Id") ON DELETE CASCADE
);
CREATE TABLE "MangaFile" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_MangaFile" PRIMARY KEY AUTOINCREMENT,
    "ChapterId" INTEGER NOT NULL,
    "FilePath" TEXT NULL,
    "Format" INTEGER NOT NULL,
    "Pages" INTEGER NOT NULL, "LastModified" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastFileAnalysis" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "Created" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "Bytes" INTEGER NOT NULL DEFAULT 0, "Extension" TEXT NULL, "CreatedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastFileAnalysisUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModifiedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "FileName" TEXT NULL, "KoreaderHash" TEXT NULL, "AnalyzedFileWriteTimeUtc" TEXT NULL, "FileLastWriteTimeUtc" TEXT NULL,
    CONSTRAINT "FK_MangaFile_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ServerSetting" (
    "Key" INTEGER NOT NULL CONSTRAINT "PK_ServerSetting" PRIMARY KEY,
    "RowVersion" INTEGER NOT NULL,
    "Value" TEXT NULL
);
CREATE TABLE "SeriesMetadata" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_SeriesMetadata" PRIMARY KEY AUTOINCREMENT,
    "SeriesId" INTEGER NOT NULL,
    "RowVersion" INTEGER NOT NULL, "Summary" TEXT NULL, "AgeRating" INTEGER NOT NULL DEFAULT 0, "ReleaseYear" INTEGER NOT NULL DEFAULT 0, "Language" TEXT NULL, "TotalCount" INTEGER NOT NULL DEFAULT 0, "PublicationStatus" INTEGER NOT NULL DEFAULT 0, "AgeRatingLocked" INTEGER NOT NULL DEFAULT 0, "CharacterLocked" INTEGER NOT NULL DEFAULT 0, "ColoristLocked" INTEGER NOT NULL DEFAULT 0, "CoverArtistLocked" INTEGER NOT NULL DEFAULT 0, "EditorLocked" INTEGER NOT NULL DEFAULT 0, "GenresLocked" INTEGER NOT NULL DEFAULT 0, "InkerLocked" INTEGER NOT NULL DEFAULT 0, "LanguageLocked" INTEGER NOT NULL DEFAULT 0, "LettererLocked" INTEGER NOT NULL DEFAULT 0, "PencillerLocked" INTEGER NOT NULL DEFAULT 0, "PublicationStatusLocked" INTEGER NOT NULL DEFAULT 0, "PublisherLocked" INTEGER NOT NULL DEFAULT 0, "SummaryLocked" INTEGER NOT NULL DEFAULT 0, "TagsLocked" INTEGER NOT NULL DEFAULT 0, "TranslatorLocked" INTEGER NOT NULL DEFAULT 0, "WriterLocked" INTEGER NOT NULL DEFAULT 0, "MaxCount" INTEGER NOT NULL DEFAULT 0, "ReleaseYearLocked" INTEGER NOT NULL DEFAULT 0, "WebLinks" TEXT NULL DEFAULT '', "ImprintLocked" INTEGER NOT NULL DEFAULT 0, "LocationLocked" INTEGER NOT NULL DEFAULT 0, "TeamLocked" INTEGER NOT NULL DEFAULT 0, "KPlusOverrides" TEXT NULL DEFAULT '[]',
    CONSTRAINT "FK_SeriesMetadata_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "CollectionTagSeriesMetadata" (
    "CollectionTagsId" INTEGER NOT NULL,
    "SeriesMetadatasId" INTEGER NOT NULL,
    CONSTRAINT "PK_CollectionTagSeriesMetadata" PRIMARY KEY ("CollectionTagsId", "SeriesMetadatasId"),
    CONSTRAINT "FK_CollectionTagSeriesMetadata_CollectionTag_CollectionTagsId" FOREIGN KEY ("CollectionTagsId") REFERENCES "CollectionTag" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_CollectionTagSeriesMetadata_SeriesMetadata_SeriesMetadatasId" FOREIGN KEY ("SeriesMetadatasId") REFERENCES "SeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ReadingListItem" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ReadingListItem" PRIMARY KEY AUTOINCREMENT,
    "ChapterId" INTEGER NOT NULL,
    "Order" INTEGER NOT NULL,
    "ReadingListId" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    CONSTRAINT "FK_ReadingListItem_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListItem_ReadingList_ReadingListId" FOREIGN KEY ("ReadingListId") REFERENCES "ReadingList" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListItem_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListItem_Volume_VolumeId" FOREIGN KEY ("VolumeId") REFERENCES "Volume" ("Id") ON DELETE CASCADE
);
CREATE TABLE "CollectionTag" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_CollectionTag" PRIMARY KEY AUTOINCREMENT,
    "CoverImage" TEXT NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "NormalizedTitle" TEXT NULL,
    "Promoted" INTEGER NOT NULL,
    "RowVersion" INTEGER NOT NULL,
    "Summary" TEXT NULL,
    "Title" TEXT NULL
);
CREATE TABLE "GenreSeriesMetadata" (
    "GenresId" INTEGER NOT NULL,
    "SeriesMetadatasId" INTEGER NOT NULL,
    CONSTRAINT "PK_GenreSeriesMetadata" PRIMARY KEY ("GenresId", "SeriesMetadatasId"),
    CONSTRAINT "FK_GenreSeriesMetadata_Genre_GenresId" FOREIGN KEY ("GenresId") REFERENCES "Genre" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_GenreSeriesMetadata_SeriesMetadata_SeriesMetadatasId" FOREIGN KEY ("SeriesMetadatasId") REFERENCES "SeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ChapterTag" (
    "ChaptersId" INTEGER NOT NULL,
    "TagsId" INTEGER NOT NULL,
    CONSTRAINT "PK_ChapterTag" PRIMARY KEY ("ChaptersId", "TagsId"),
    CONSTRAINT "FK_ChapterTag_Chapter_ChaptersId" FOREIGN KEY ("ChaptersId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ChapterTag_Tag_TagsId" FOREIGN KEY ("TagsId") REFERENCES "Tag" ("Id") ON DELETE CASCADE
);
CREATE TABLE "SeriesMetadataTag" (
    "SeriesMetadatasId" INTEGER NOT NULL,
    "TagsId" INTEGER NOT NULL,
    CONSTRAINT "PK_SeriesMetadataTag" PRIMARY KEY ("SeriesMetadatasId", "TagsId"),
    CONSTRAINT "FK_SeriesMetadataTag_SeriesMetadata_SeriesMetadatasId" FOREIGN KEY ("SeriesMetadatasId") REFERENCES "SeriesMetadata" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_SeriesMetadataTag_Tag_TagsId" FOREIGN KEY ("TagsId") REFERENCES "Tag" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ChapterGenre" (
    "ChaptersId" INTEGER NOT NULL,
    "GenresId" INTEGER NOT NULL,
    CONSTRAINT "PK_ChapterGenre" PRIMARY KEY ("ChaptersId", "GenresId"),
    CONSTRAINT "FK_ChapterGenre_Chapter_ChaptersId" FOREIGN KEY ("ChaptersId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ChapterGenre_Genre_GenresId" FOREIGN KEY ("GenresId") REFERENCES "Genre" ("Id") ON DELETE CASCADE
);
CREATE TABLE "SiteTheme" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_SiteTheme" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "FileName" TEXT NULL,
    "IsDefault" INTEGER NOT NULL,
    "Provider" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL
, "CreatedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModifiedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "Author" TEXT NULL, "CompatibleVersion" TEXT NULL, "Description" TEXT NULL, "GitHubPath" TEXT NULL, "PreviewUrls" TEXT NULL, "ShaHash" TEXT NULL);
CREATE TABLE "Device" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Device" PRIMARY KEY AUTOINCREMENT,
    "IpAddress" TEXT NULL,
    "Name" TEXT NULL,
    "EmailAddress" TEXT NULL,
    "Platform" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    "LastUsed" TEXT NOT NULL,
    "Created" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL, "CreatedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModifiedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastUsedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00',
    CONSTRAINT "FK_Device_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "SeriesRelation" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_SeriesRelation" PRIMARY KEY AUTOINCREMENT,
    "RelationKind" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "TargetSeriesId" INTEGER NOT NULL,
    CONSTRAINT "FK_SeriesRelation_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_SeriesRelation_Series_TargetSeriesId" FOREIGN KEY ("TargetSeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ServerStatistics" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ServerStatistics" PRIMARY KEY AUTOINCREMENT,
    "Year" INTEGER NOT NULL,
    "SeriesCount" INTEGER NOT NULL,
    "VolumeCount" INTEGER NOT NULL,
    "ChapterCount" INTEGER NOT NULL,
    "FileCount" INTEGER NOT NULL,
    "UserCount" INTEGER NOT NULL,
    "GenreCount" INTEGER NOT NULL,
    "PersonCount" INTEGER NOT NULL,
    "TagCount" INTEGER NOT NULL
);
CREATE TABLE "Tag" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Tag" PRIMARY KEY AUTOINCREMENT,
    "NormalizedTitle" TEXT NULL,
    "Title" TEXT NULL
);
CREATE TABLE "Genre" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Genre" PRIMARY KEY AUTOINCREMENT,
    "NormalizedTitle" TEXT NULL,
    "Title" TEXT NULL
);
CREATE TABLE "AppUserProgresses" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserProgresses" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "BookScrollId" TEXT NULL,
    "ChapterId" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "PagesRead" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL, "TotalReads" INTEGER NOT NULL DEFAULT 0, "KoboSpan" TEXT NULL,
    CONSTRAINT "FK_AppUserProgresses_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserProgresses_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserProgresses_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ScrobbleHold" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ScrobbleHold" PRIMARY KEY AUTOINCREMENT,
    "SeriesId" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    CONSTRAINT "FK_ScrobbleHold_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleHold_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserOnDeckRemoval" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserOnDeckRemoval" PRIMARY KEY AUTOINCREMENT,
    "SeriesId" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserOnDeckRemoval_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserOnDeckRemoval_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserTableOfContent" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserTableOfContent" PRIMARY KEY AUTOINCREMENT,
    "PageNumber" INTEGER NOT NULL,
    "Title" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    "ChapterId" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "BookScrollId" TEXT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "AppUserId" INTEGER NOT NULL, "ChapterTitle" TEXT NULL, "SelectedText" TEXT NULL,
    CONSTRAINT "FK_AppUserTableOfContent_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserTableOfContent_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserTableOfContent_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserSmartFilter" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserSmartFilter" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "Filter" TEXT NULL,
    "AppUserId" INTEGER NOT NULL, "EntityType" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "FK_AppUserSmartFilter_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserDashboardStream" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserDashboardStream" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "IsProvided" INTEGER NOT NULL,
    "Order" INTEGER NOT NULL,
    "StreamType" INTEGER NOT NULL DEFAULT 4,
    "Visible" INTEGER NOT NULL,
    "SmartFilterId" INTEGER NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserDashboardStream_AppUserSmartFilter_SmartFilterId" FOREIGN KEY ("SmartFilterId") REFERENCES "AppUserSmartFilter" ("Id"),
    CONSTRAINT "FK_AppUserDashboardStream_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserExternalSource" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserExternalSource" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "Host" TEXT NULL,
    "ApiKey" TEXT NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserExternalSource_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserSideNavStream" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserSideNavStream" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "IsProvided" INTEGER NOT NULL,
    "Order" INTEGER NOT NULL,
    "LibraryId" INTEGER NULL,
    "ExternalSourceId" INTEGER NULL,
    "StreamType" INTEGER NOT NULL DEFAULT 5,
    "Visible" INTEGER NOT NULL,
    "SmartFilterId" INTEGER NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserSideNavStream_AppUserSmartFilter_SmartFilterId" FOREIGN KEY ("SmartFilterId") REFERENCES "AppUserSmartFilter" ("Id"),
    CONSTRAINT "FK_AppUserSideNavStream_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "LibraryFileTypeGroup" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_LibraryFileTypeGroup" PRIMARY KEY AUTOINCREMENT,
    "LibraryId" INTEGER NOT NULL,
    "FileTypeGroup" INTEGER NOT NULL,
    CONSTRAINT "FK_LibraryFileTypeGroup_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE
);
CREATE TABLE "LibraryExcludePattern" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_LibraryExcludePattern" PRIMARY KEY AUTOINCREMENT,
    "Pattern" TEXT NULL,
    "LibraryId" INTEGER NOT NULL,
    CONSTRAINT "FK_LibraryExcludePattern_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ExternalSeriesMetadata" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ExternalSeriesMetadata" PRIMARY KEY AUTOINCREMENT,
    "AverageExternalRating" INTEGER NOT NULL,
    "AniListId" INTEGER NOT NULL,
    "MalId" INTEGER NOT NULL,
    "GoogleBooksId" TEXT NULL,
    "ValidUntilUtc" TEXT NOT NULL,
    "SeriesId" INTEGER NOT NULL, "CbrId" INTEGER NOT NULL DEFAULT 0, "Created" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "CreatedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModified" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModifiedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "HardcoverId" INTEGER NOT NULL DEFAULT 0, "MangabakaId" INTEGER NOT NULL DEFAULT 0, "Provider" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "FK_ExternalSeriesMetadata_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ExternalRatingExternalSeriesMetadata" (
    "ExternalRatingsId" INTEGER NOT NULL,
    "ExternalSeriesMetadatasId" INTEGER NOT NULL,
    CONSTRAINT "PK_ExternalRatingExternalSeriesMetadata" PRIMARY KEY ("ExternalRatingsId", "ExternalSeriesMetadatasId"),
    CONSTRAINT "FK_ExternalRatingExternalSeriesMetadata_ExternalRating_ExternalRatingsId" FOREIGN KEY ("ExternalRatingsId") REFERENCES "ExternalRating" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ExternalRatingExternalSeriesMetadata_ExternalSeriesMetadata_ExternalSeriesMetadatasId" FOREIGN KEY ("ExternalSeriesMetadatasId") REFERENCES "ExternalSeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ExternalRecommendationExternalSeriesMetadata" (
    "ExternalRecommendationsId" INTEGER NOT NULL,
    "ExternalSeriesMetadatasId" INTEGER NOT NULL,
    CONSTRAINT "PK_ExternalRecommendationExternalSeriesMetadata" PRIMARY KEY ("ExternalRecommendationsId", "ExternalSeriesMetadatasId"),
    CONSTRAINT "FK_ExternalRecommendationExternalSeriesMetadata_ExternalRecommendation_ExternalRecommendationsId" FOREIGN KEY ("ExternalRecommendationsId") REFERENCES "ExternalRecommendation" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ExternalRecommendationExternalSeriesMetadata_ExternalSeriesMetadata_ExternalSeriesMetadatasId" FOREIGN KEY ("ExternalSeriesMetadatasId") REFERENCES "ExternalSeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ExternalReviewExternalSeriesMetadata" (
    "ExternalReviewsId" INTEGER NOT NULL,
    "ExternalSeriesMetadatasId" INTEGER NOT NULL,
    CONSTRAINT "PK_ExternalReviewExternalSeriesMetadata" PRIMARY KEY ("ExternalReviewsId", "ExternalSeriesMetadatasId"),
    CONSTRAINT "FK_ExternalReviewExternalSeriesMetadata_ExternalReview_ExternalReviewsId" FOREIGN KEY ("ExternalReviewsId") REFERENCES "ExternalReview" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ExternalReviewExternalSeriesMetadata_ExternalSeriesMetadata_ExternalSeriesMetadatasId" FOREIGN KEY ("ExternalSeriesMetadatasId") REFERENCES "ExternalSeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserWantToRead" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserWantToRead" PRIMARY KEY AUTOINCREMENT,
    "SeriesId" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserWantToRead_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserWantToRead_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ManualMigrationHistory" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ManualMigrationHistory" PRIMARY KEY AUTOINCREMENT,
    "ProductVersion" TEXT NULL,
    "Name" TEXT NULL,
    "RanAt" TEXT NOT NULL
);
CREATE TABLE "SeriesBlacklist" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_SeriesBlacklist" PRIMARY KEY AUTOINCREMENT,
    "SeriesId" INTEGER NOT NULL,
    "LastChecked" TEXT NOT NULL,
    CONSTRAINT "FK_SeriesBlacklist_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ExternalRecommendation" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ExternalRecommendation" PRIMARY KEY AUTOINCREMENT,
    "AniListId" INTEGER NULL,
    "CoverUrl" TEXT NULL,
    "MalId" INTEGER NULL,
    "Name" TEXT NULL,
    "Provider" INTEGER NOT NULL,
    "SeriesId" INTEGER NULL,
    "Summary" TEXT NULL,
    "Url" TEXT NULL
, "HardCoverId" INTEGER NULL, "MangaBakaId" INTEGER NULL, "MetadataProvider" INTEGER NOT NULL DEFAULT 0, "RecommendationSource" INTEGER NOT NULL DEFAULT 0, "AgeRating" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "AppUserCollectionSeries" (
    "CollectionsId" INTEGER NOT NULL,
    "ItemsId" INTEGER NOT NULL,
    CONSTRAINT "PK_AppUserCollectionSeries" PRIMARY KEY ("CollectionsId", "ItemsId"),
    CONSTRAINT "FK_AppUserCollectionSeries_AppUserCollection_CollectionsId" FOREIGN KEY ("CollectionsId") REFERENCES "AppUserCollection" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserCollectionSeries_Series_ItemsId" FOREIGN KEY ("ItemsId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ChapterPeople" (
    "ChapterId" INTEGER NOT NULL,
    "PersonId" INTEGER NOT NULL,
    "Role" INTEGER NOT NULL, "KavitaPlusConnection" INTEGER NOT NULL DEFAULT 0, "OrderWeight" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "PK_ChapterPeople" PRIMARY KEY ("ChapterId", "PersonId", "Role"),
    CONSTRAINT "FK_ChapterPeople_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ChapterPeople_Person_PersonId" FOREIGN KEY ("PersonId") REFERENCES "Person" ("Id") ON DELETE CASCADE
);
CREATE TABLE "SeriesMetadataPeople" (
    "SeriesMetadataId" INTEGER NOT NULL,
    "PersonId" INTEGER NOT NULL,
    "Role" INTEGER NOT NULL, "KavitaPlusConnection" INTEGER NOT NULL DEFAULT 0, "OrderWeight" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "PK_SeriesMetadataPeople" PRIMARY KEY ("SeriesMetadataId", "PersonId", "Role"),
    CONSTRAINT "FK_SeriesMetadataPeople_Person_PersonId" FOREIGN KEY ("PersonId") REFERENCES "Person" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_SeriesMetadataPeople_SeriesMetadata_SeriesMetadataId" FOREIGN KEY ("SeriesMetadataId") REFERENCES "SeriesMetadata" ("Id") ON DELETE CASCADE
);
CREATE TABLE "EmailHistory" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_EmailHistory" PRIMARY KEY AUTOINCREMENT,
    "Sent" INTEGER NOT NULL,
    "SendDate" TEXT NOT NULL,
    "EmailTemplate" TEXT NULL,
    "Subject" TEXT NULL,
    "Body" TEXT NULL,
    "DeliveryStatus" TEXT NULL,
    "ErrorMessage" TEXT NULL,
    "AppUserId" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    CONSTRAINT "FK_EmailHistory_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "MetadataSettings" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_MetadataSettings" PRIMARY KEY AUTOINCREMENT,
    "Enabled" INTEGER NOT NULL DEFAULT 1,
    "EnableSummary" INTEGER NOT NULL,
    "EnablePublicationStatus" INTEGER NOT NULL,
    "EnableRelationships" INTEGER NOT NULL,
    "EnablePeople" INTEGER NOT NULL,
    "EnableStartDate" INTEGER NOT NULL,
    "EnableLocalizedName" INTEGER NOT NULL,
    "EnableGenres" INTEGER NOT NULL,
    "EnableTags" INTEGER NOT NULL,
    "FirstLastPeopleNaming" INTEGER NOT NULL,
    "AgeRatingMappings" TEXT NULL,
    "Blacklist" TEXT NULL,
    "Whitelist" TEXT NULL,
    "PersonRoles" TEXT NULL
, "EnableCoverImage" INTEGER NOT NULL DEFAULT 1, "Overrides" TEXT NULL, "EnableChapterCoverImage" INTEGER NOT NULL DEFAULT 0, "EnableChapterPublisher" INTEGER NOT NULL DEFAULT 0, "EnableChapterReleaseDate" INTEGER NOT NULL DEFAULT 0, "EnableChapterSummary" INTEGER NOT NULL DEFAULT 0, "EnableChapterTitle" INTEGER NOT NULL DEFAULT 0, "EnableExtendedMetadataProcessing" INTEGER NOT NULL DEFAULT 0, "EnableName" INTEGER NOT NULL DEFAULT 0, "EnableVolumeCoverImage" INTEGER NOT NULL DEFAULT 0, "GlobalLocalizedNameLanguages" TEXT NULL DEFAULT 'ja-Latn', "GlobalNameLanguages" TEXT NULL DEFAULT 'en', "LibraryLanguageTitleOverrides" TEXT NULL DEFAULT '{}', "EnableAgeRating" INTEGER NOT NULL DEFAULT 1, "ExternalAgeRatingMappings" TEXT NULL, "FilterAboveWeight" INTEGER NULL);
CREATE TABLE "MetadataFieldMapping" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_MetadataFieldMapping" PRIMARY KEY AUTOINCREMENT,
    "SourceType" INTEGER NOT NULL,
    "DestinationType" INTEGER NOT NULL,
    "SourceValue" TEXT NULL,
    "DestinationValue" TEXT NULL,
    "ExcludeFromSource" INTEGER NOT NULL,
    "MetadataSettingsId" INTEGER NOT NULL,
    CONSTRAINT "FK_MetadataFieldMapping_MetadataSettings_MetadataSettingsId" FOREIGN KEY ("MetadataSettingsId") REFERENCES "MetadataSettings" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserChapterRating" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserChapterRating" PRIMARY KEY AUTOINCREMENT,
    "Rating" REAL NOT NULL,
    "HasBeenRated" INTEGER NOT NULL,
    "Review" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    "ChapterId" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL, "Created" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "CreatedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModified" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00', "LastModifiedUtc" TEXT NOT NULL DEFAULT '0001-01-01 00:00:00',
    CONSTRAINT "FK_AppUserChapterRating_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserChapterRating_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserChapterRating_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "PersonAlias" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_PersonAlias" PRIMARY KEY AUTOINCREMENT,
    "Alias" TEXT NULL,
    "NormalizedAlias" TEXT NULL,
    "PersonId" INTEGER NOT NULL,
    CONSTRAINT "FK_PersonAlias_Person_PersonId" FOREIGN KEY ("PersonId") REFERENCES "Person" ("Id") ON DELETE CASCADE
);
CREATE TABLE "EpubFont" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_EpubFont" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "FileName" TEXT NULL,
    "Provider" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL
, "Family" TEXT NULL, "Style" TEXT NULL, "Weight" TEXT NULL);
CREATE TABLE "AppUserAnnotation" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserAnnotation" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "ChapterId" INTEGER NOT NULL,
    "ChapterTitle" TEXT NULL,
    "Comment" TEXT NULL,
    "CommentHtml" TEXT NULL,
    "CommentPlainText" TEXT NULL,
    "ContainsSpoiler" INTEGER NOT NULL,
    "Context" TEXT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "EndingXPath" TEXT NULL,
    "HighlightCount" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "Likes" TEXT NULL DEFAULT '[]',
    "PageNumber" INTEGER NOT NULL,
    "SelectedSlotIndex" INTEGER NOT NULL,
    "SelectedText" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    "XPath" TEXT NULL, "KoboId" TEXT NULL,
    CONSTRAINT "FK_AppUserAnnotation_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserAnnotation_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserAnnotation_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserAnnotation_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserAuthKey" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserAuthKey" PRIMARY KEY AUTOINCREMENT,
    "Key" TEXT NULL,
    "Name" TEXT NULL,
    "CreatedAtUtc" TEXT NOT NULL,
    "ExpiresAtUtc" TEXT NULL,
    "LastAccessedAtUtc" TEXT NULL,
    "Provider" INTEGER NOT NULL DEFAULT 0,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserAuthKey_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserReadingSession" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserReadingSession" PRIMARY KEY AUTOINCREMENT,
    "StartTime" TEXT NOT NULL,
    "StartTimeUtc" TEXT NOT NULL,
    "EndTime" TEXT NULL,
    "EndTimeUtc" TEXT NULL,
    "IsActive" INTEGER NOT NULL DEFAULT 1,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "AppUserId" INTEGER NOT NULL, "IsGenerated" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "FK_AppUserReadingSession_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ClientDevice" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ClientDevice" PRIMARY KEY AUTOINCREMENT,
    "UiFingerprint" TEXT NULL,
    "DeviceFingerprint" TEXT NOT NULL,
    "FriendlyName" TEXT NOT NULL,
    "CurrentClientInfo" TEXT NOT NULL DEFAULT '{"UserAgent":"","IpAddress":"","AuthType":0,"ClientType":0,"AppVersion":null,"Browser":null,"BrowserVersion":null,"Platform":0,"DeviceType":null,"ScreenWidth":null,"ScreenHeight":null,"Orientation":null,"CapturedAt":"0001-01-01T00:00:00"}',
    "FirstSeenUtc" TEXT NOT NULL,
    "LastSeenUtc" TEXT NOT NULL,
    "IsActive" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    CONSTRAINT "FK_ClientDevice_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ClientDeviceHistory" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ClientDeviceHistory" PRIMARY KEY AUTOINCREMENT,
    "DeviceId" INTEGER NOT NULL,
    "ClientInfo" TEXT NULL DEFAULT '{"UserAgent":"","IpAddress":"","AuthType":0,"ClientType":0,"AppVersion":null,"Browser":null,"BrowserVersion":null,"Platform":0,"DeviceType":null,"ScreenWidth":null,"ScreenHeight":null,"Orientation":null,"CapturedAt":"0001-01-01T00:00:00"}',
    "CapturedAtUtc" TEXT NOT NULL,
    CONSTRAINT "FK_ClientDeviceHistory_ClientDevice_DeviceId" FOREIGN KEY ("DeviceId") REFERENCES "ClientDevice" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserRating" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserRating" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "HasBeenRated" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "Rating" REAL NOT NULL,
    "Review" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserRating_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserRating_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserReadingSessionActivityData" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserReadingSessionActivityData" PRIMARY KEY AUTOINCREMENT,
    "AppUserReadingSessionId" INTEGER NOT NULL,
    "ChapterId" INTEGER NOT NULL,
    "ClientInfo" TEXT NULL,
    "DeviceIds" TEXT NOT NULL,
    "EndBookScrollId" TEXT NULL,
    "EndPage" INTEGER NOT NULL,
    "EndTime" TEXT NULL,
    "EndTimeUtc" TEXT NULL,
    "Format" INTEGER NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "PagesRead" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "StartBookScrollId" TEXT NULL,
    "StartPage" INTEGER NOT NULL,
    "StartTime" TEXT NOT NULL,
    "StartTimeUtc" TEXT NOT NULL,
    "TotalPages" INTEGER NOT NULL,
    "TotalWords" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    "WordsRead" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserReadingSessionActivityData_AppUserReadingSession_AppUserReadingSessionId" FOREIGN KEY ("AppUserReadingSessionId") REFERENCES "AppUserReadingSession" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserReadingSessionActivityData_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserReadingSessionActivityData_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserReadingSessionActivityData_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserReadingSessionActivityData_Volume_VolumeId" FOREIGN KEY ("VolumeId") REFERENCES "Volume" ("Id") ON DELETE CASCADE
);
CREATE TABLE "DataProtectionKeys" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_DataProtectionKeys" PRIMARY KEY AUTOINCREMENT,
    "FriendlyName" TEXT NULL,
    "Xml" TEXT NULL
);
CREATE TABLE "AppUserReadingProfiles" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserReadingProfiles" PRIMARY KEY AUTOINCREMENT,
    "AllowAutomaticWebtoonReaderDetection" INTEGER NOT NULL DEFAULT 1,
    "AppUserId" INTEGER NOT NULL,
    "AutoCloseMenu" INTEGER NOT NULL,
    "BackgroundColor" TEXT NULL DEFAULT '#000000',
    "BookReaderFontFamily" TEXT NULL,
    "BookReaderFontSize" INTEGER NOT NULL,
    "BookReaderImmersiveMode" INTEGER NOT NULL,
    "BookReaderLayoutMode" INTEGER NOT NULL,
    "BookReaderLineSpacing" INTEGER NOT NULL,
    "BookReaderMargin" INTEGER NOT NULL,
    "BookReaderReadingDirection" INTEGER NOT NULL,
    "BookReaderTapToPaginate" INTEGER NOT NULL,
    "BookReaderWritingStyle" INTEGER NOT NULL DEFAULT 0,
    "BookThemeName" TEXT NULL DEFAULT 'Dark',
    "DeviceIds" TEXT NULL DEFAULT '[]',
    "DisableWidthOverride" INTEGER NOT NULL,
    "EmulateBook" INTEGER NOT NULL,
    "Kind" INTEGER NOT NULL,
    "LayoutMode" INTEGER NOT NULL,
    "LibraryIds" TEXT NULL DEFAULT '[]',
    "Name" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "PageSplitOption" INTEGER NOT NULL,
    "PdfScrollMode" INTEGER NOT NULL,
    "PdfSpreadMode" INTEGER NOT NULL,
    "PdfTheme" INTEGER NOT NULL,
    "ReaderMode" INTEGER NOT NULL,
    "ReadingDirection" INTEGER NOT NULL,
    "ScalingOption" INTEGER NOT NULL,
    "SeriesIds" TEXT NULL DEFAULT '[]',
    "ShowScreenHints" INTEGER NOT NULL,
    "SwipeToPaginate" INTEGER NOT NULL,
    "WidthOverride" INTEGER NULL, "BookReaderDisableBookmarkIcon" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "FK_AppUserReadingProfiles_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserReadingHistory" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserReadingHistory" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "ClientInfoUsed" TEXT NULL DEFAULT '[]',
    "Data" TEXT NULL DEFAULT '{"TotalMinutesRead":0,"TotalPagesRead":0,"TotalWordsRead":0,"LongestSessionMinutes":0,"Activities":[],"SeriesIds":null,"ChapterIds":null}',
    "DateUtc" TEXT NOT NULL,
    CONSTRAINT "FK_AppUserReadingHistory_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ReadingListRemapRule" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ReadingListRemapRule" PRIMARY KEY AUTOINCREMENT,
    "NormalizedCblSeriesName" TEXT NOT NULL,
    "CblVolume" TEXT NULL,
    "CblNumber" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    "VolumeId" INTEGER NULL,
    "ChapterId" INTEGER NULL,
    "CblSeriesName" TEXT NOT NULL,
    "SeriesNameAtMapping" TEXT NOT NULL,
    "IsGlobal" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    CONSTRAINT "FK_ReadingListRemapRule_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListRemapRule_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_ReadingListRemapRule_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListRemapRule_Volume_VolumeId" FOREIGN KEY ("VolumeId") REFERENCES "Volume" ("Id") ON DELETE SET NULL
);
CREATE TABLE "ReadingListTag" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ReadingListTag" PRIMARY KEY AUTOINCREMENT,
    "Title" TEXT NULL,
    "NormalizedTitle" TEXT NULL
);
CREATE TABLE "ReadingListReadingListTag" (
    "ReadingListsId" INTEGER NOT NULL,
    "TagsId" INTEGER NOT NULL,
    CONSTRAINT "PK_ReadingListReadingListTag" PRIMARY KEY ("ReadingListsId", "TagsId"),
    CONSTRAINT "FK_ReadingListReadingListTag_ReadingListTag_TagsId" FOREIGN KEY ("TagsId") REFERENCES "ReadingListTag" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingListReadingListTag_ReadingList_ReadingListsId" FOREIGN KEY ("ReadingListsId") REFERENCES "ReadingList" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ScrobbleRuleHistory" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ScrobbleRuleHistory" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "Provider" INTEGER NOT NULL,
    "RuleKind" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "ChapterId" INTEGER NULL,
    "RuleHash" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "ScrobbleEventId" INTEGER NULL,
    CONSTRAINT "FK_ScrobbleRuleHistory_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleRuleHistory_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleRuleHistory_ScrobbleEvent_ScrobbleEventId" FOREIGN KEY ("ScrobbleEventId") REFERENCES "ScrobbleEvent" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_ScrobbleRuleHistory_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "KavitaPlusAuditLogs" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_KavitaPlusAuditLogs" PRIMARY KEY AUTOINCREMENT,
    "Category" INTEGER NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "ErrorMessage" TEXT NULL,
    "EventType" INTEGER NOT NULL,
    "HasRetried" INTEGER NOT NULL,
    "Payload" TEXT NULL,
    "ScrobbleErrorId" INTEGER NULL,
    "SeriesId" INTEGER NULL,
    "Status" INTEGER NOT NULL,
    "SubjectId" INTEGER NULL,
    "SubjectType" INTEGER NOT NULL,
    "UserId" INTEGER NULL,
    CONSTRAINT "FK_KavitaPlusAuditLogs_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_KavitaPlusAuditLogs_ScrobbleError_ScrobbleErrorId" FOREIGN KEY ("ScrobbleErrorId") REFERENCES "ScrobbleError" ("Id") ON DELETE SET NULL
);
CREATE TABLE "ExternalReview" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ExternalReview" PRIMARY KEY AUTOINCREMENT,
    "Authority" INTEGER NOT NULL,
    "Body" TEXT NULL,
    "BodyJustText" TEXT NULL,
    "ChapterId" INTEGER NULL,
    "Provider" INTEGER NOT NULL,
    "Rating" INTEGER NOT NULL,
    "RawBody" TEXT NULL,
    "Score" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "SiteUrl" TEXT NULL,
    "Tagline" TEXT NULL,
    "TotalVotes" INTEGER NOT NULL,
    "Username" TEXT NULL,
    CONSTRAINT "FK_ExternalReview_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ScrobbleError" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ScrobbleError" PRIMARY KEY AUTOINCREMENT,
    "ChapterId" INTEGER NULL,
    "Comment" TEXT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "Details" TEXT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "ScrobbleEventId" INTEGER NOT NULL,
    "ScrobbleEventId1" INTEGER NULL,
    "SeriesId" INTEGER NOT NULL, "Provider" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "FK_ScrobbleError_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleError_ScrobbleEvent_ScrobbleEventId1" FOREIGN KEY ("ScrobbleEventId1") REFERENCES "ScrobbleEvent" ("Id"),
    CONSTRAINT "FK_ScrobbleError_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ScrobbleEvent" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ScrobbleEvent" PRIMARY KEY AUTOINCREMENT,
    "AniListId" INTEGER NULL,
    "AppUserId" INTEGER NOT NULL,
    "ChapterId" INTEGER NULL,
    "ChapterNumber" INTEGER NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "ErrorDetails" TEXT NULL,
    "Format" INTEGER NOT NULL,
    "HardcoverId" INTEGER NULL,
    "IsBackFill" INTEGER NOT NULL,
    "IsErrored" INTEGER NOT NULL,
    "IsProcessed" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "MalId" INTEGER NULL,
    "MangabakaId" INTEGER NULL,
    "ProcessDateUtc" TEXT NULL,
    "Progress" REAL NULL,
    "Rating" REAL NULL,
    "ReadStatus" INTEGER NULL,
    "ReviewBody" TEXT NULL,
    "ReviewTitle" TEXT NULL,
    "RuleHashSnapshot" TEXT NULL,
    "ScrobbleEventType" INTEGER NOT NULL,
    "ScrobbleProvider" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "TransitionRuleKind" INTEGER NULL,
    "VolumeNumber" REAL NULL,
    CONSTRAINT "FK_ScrobbleEvent_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleEvent_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleEvent_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ScrobbleEvent_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "MediaError" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_MediaError" PRIMARY KEY AUTOINCREMENT,
    "Bytes" INTEGER NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "Details" TEXT NOT NULL,
    "Extension" TEXT NOT NULL,
    "FileLastWriteTimeUtc" TEXT NULL,
    "FilePath" TEXT NOT NULL,
    "IsDismissed" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LastSeenUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NULL,
    "Producer" INTEGER NOT NULL,
    "Reason" INTEGER NOT NULL,
    "SeriesId" INTEGER NULL,
    CONSTRAINT "FK_MediaError_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_MediaError_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "FolderPath" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_FolderPath" PRIMARY KEY AUTOINCREMENT,
    "LibraryId" INTEGER NOT NULL,
    "Path" TEXT NULL,
    CONSTRAINT "FK_FolderPath_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE
);
CREATE TABLE "ImageFile" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ImageFile" PRIMARY KEY AUTOINCREMENT,
    "Kind" INTEGER NOT NULL,
    "FileName" TEXT NOT NULL,
    "Origin" INTEGER NOT NULL,
    "Format" INTEGER NULL,
    "Width" INTEGER NULL,
    "Height" INTEGER NULL,
    "SourceWidth" INTEGER NULL,
    "SourceHeight" INTEGER NULL,
    "Key" TEXT NULL,
    "InputHash" TEXT NULL,
    "PrimaryColor" TEXT NULL,
    "SecondaryColor" TEXT NULL,
    "Created" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL
);
CREATE TABLE "ExternalRating" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ExternalRating" PRIMARY KEY AUTOINCREMENT,
    "Authority" INTEGER NOT NULL,
    "AverageScore" INTEGER NOT NULL,
    "ChapterId" INTEGER NULL,
    "Provider" INTEGER NOT NULL,
    "ProviderUrl" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    CONSTRAINT "FK_ExternalRating_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserBookmark" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserBookmark" PRIMARY KEY AUTOINCREMENT,
    "AppUserId" INTEGER NOT NULL,
    "ChapterId" INTEGER NOT NULL,
    "ChapterTitle" TEXT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "FileName" TEXT NULL,
    "ImageFileId" INTEGER NULL,
    "ImageOffset" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "Page" INTEGER NOT NULL,
    "SeriesId" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    "XPath" TEXT NULL,
    CONSTRAINT "FK_AppUserBookmark_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserBookmark_Chapter_ChapterId" FOREIGN KEY ("ChapterId") REFERENCES "Chapter" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserBookmark_ImageFile_ImageFileId" FOREIGN KEY ("ImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_AppUserBookmark_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserBookmark_Volume_VolumeId" FOREIGN KEY ("VolumeId") REFERENCES "Volume" ("Id") ON DELETE CASCADE
);
CREATE TABLE "AppUserCollection" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserCollection" PRIMARY KEY AUTOINCREMENT,
    "AgeRating" INTEGER NOT NULL DEFAULT 0,
    "AppUserId" INTEGER NOT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LastSyncUtc" TEXT NOT NULL,
    "MissingSeriesFromSource" TEXT NULL,
    "NormalizedTitle" TEXT NULL,
    "PrimaryColor" TEXT NULL,
    "Promoted" INTEGER NOT NULL,
    "SecondaryColor" TEXT NULL,
    "Source" INTEGER NOT NULL,
    "SourceUrl" TEXT NULL,
    "Summary" TEXT NULL,
    "Title" TEXT NULL,
    "TotalSourceCount" INTEGER NOT NULL,
    CONSTRAINT "FK_AppUserCollection_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserCollection_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL
);
CREATE TABLE "AspNetUsers" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AspNetUsers" PRIMARY KEY AUTOINCREMENT,
    "AccessFailedCount" INTEGER NOT NULL,
    "AgeRestriction" INTEGER NOT NULL,
    "AgeRestrictionIncludeUnknowns" INTEGER NOT NULL,
    "AniListAccessToken" TEXT NULL,
    "ApiKey" TEXT NULL,
    "ConcurrencyStamp" TEXT NULL,
    "ConfirmationToken" TEXT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "Email" TEXT NULL,
    "EmailConfirmed" INTEGER NOT NULL,
    "HasRunScrobbleEventGeneration" INTEGER NOT NULL,
    "IdentityProvider" INTEGER NOT NULL DEFAULT 0,
    "LastActive" TEXT NOT NULL,
    "LastActiveUtc" TEXT NOT NULL,
    "LockoutEnabled" INTEGER NOT NULL,
    "LockoutEnd" TEXT NULL,
    "MalAccessToken" TEXT NULL,
    "MalUserName" TEXT NULL,
    "NormalizedEmail" TEXT NULL,
    "NormalizedUserName" TEXT NULL,
    "OidcId" TEXT NULL,
    "PasswordHash" TEXT NULL,
    "PhoneNumber" TEXT NULL,
    "PhoneNumberConfirmed" INTEGER NOT NULL,
    "PrimaryColor" TEXT NULL,
    "RowVersion" INTEGER NOT NULL,
    "ScrobbleEventGenerationRan" TEXT NOT NULL,
    "ScrobbleProviders" TEXT NOT NULL DEFAULT '{}',
    "SecondaryColor" TEXT NULL,
    "SecurityStamp" TEXT NULL,
    "TwoFactorEnabled" INTEGER NOT NULL,
    "UserName" TEXT NULL,
    CONSTRAINT "FK_AspNetUsers_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL
);
CREATE TABLE "Chapter" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Chapter" PRIMARY KEY AUTOINCREMENT,
    "AgeRating" INTEGER NOT NULL,
    "AgeRatingLocked" INTEGER NOT NULL,
    "AlternateCount" INTEGER NOT NULL,
    "AlternateNumber" TEXT NULL,
    "AlternateSeries" TEXT NULL,
    "AniListId" INTEGER NOT NULL,
    "AverageExternalRating" REAL NOT NULL,
    "AvgHoursToRead" REAL NOT NULL,
    "CbrId" INTEGER NOT NULL,
    "CharacterLocked" INTEGER NOT NULL,
    "ColoristLocked" INTEGER NOT NULL,
    "ComicVineId" TEXT NULL,
    "Count" INTEGER NOT NULL,
    "CoverArtistLocked" INTEGER NOT NULL,
    "CoverFileWriteTimeUtc" TEXT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "EditorLocked" INTEGER NOT NULL,
    "GenresLocked" INTEGER NOT NULL,
    "HardcoverId" INTEGER NOT NULL,
    "ISBN" TEXT NULL DEFAULT '',
    "ISBNLocked" INTEGER NOT NULL,
    "ImprintLocked" INTEGER NOT NULL,
    "InkerLocked" INTEGER NOT NULL,
    "IsSpecial" INTEGER NOT NULL,
    "KPlusOverrides" TEXT NULL DEFAULT '[]',
    "Language" TEXT NULL,
    "LanguageLocked" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LettererLocked" INTEGER NOT NULL,
    "LocationLocked" INTEGER NOT NULL,
    "MalId" INTEGER NOT NULL,
    "MangaBakaId" INTEGER NOT NULL,
    "MaxHoursToRead" INTEGER NOT NULL,
    "MaxNumber" REAL NOT NULL,
    "MetronId" INTEGER NOT NULL,
    "MinHoursToRead" INTEGER NOT NULL,
    "MinNumber" REAL NOT NULL,
    "Number" TEXT NULL,
    "Pages" INTEGER NOT NULL,
    "PencillerLocked" INTEGER NOT NULL,
    "PrimaryColor" TEXT NULL,
    "PublisherLocked" INTEGER NOT NULL,
    "Range" TEXT NULL,
    "ReleaseDate" TEXT NOT NULL,
    "ReleaseDateLocked" INTEGER NOT NULL,
    "SecondaryColor" TEXT NULL,
    "SeriesGroup" TEXT NULL,
    "SortOrder" REAL NOT NULL,
    "SortOrderLocked" INTEGER NOT NULL,
    "StoryArc" TEXT NULL,
    "StoryArcNumber" TEXT NULL,
    "Summary" TEXT NULL,
    "SummaryLocked" INTEGER NOT NULL,
    "TagsLocked" INTEGER NOT NULL,
    "TeamLocked" INTEGER NOT NULL,
    "Title" TEXT NULL,
    "TitleName" TEXT NULL,
    "TitleNameLocked" INTEGER NOT NULL,
    "TotalCount" INTEGER NOT NULL,
    "TranslatorLocked" INTEGER NOT NULL,
    "VolumeId" INTEGER NOT NULL,
    "WebLinks" TEXT NULL DEFAULT '',
    "WordCount" INTEGER NOT NULL,
    "WriterLocked" INTEGER NOT NULL,
    CONSTRAINT "FK_Chapter_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_Chapter_Volume_VolumeId" FOREIGN KEY ("VolumeId") REFERENCES "Volume" ("Id") ON DELETE CASCADE
);
CREATE TABLE "Person" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Person" PRIMARY KEY AUTOINCREMENT,
    "AniListId" INTEGER NOT NULL,
    "Asin" TEXT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Description" TEXT NULL,
    "HardcoverId" TEXT NULL,
    "MalId" INTEGER NOT NULL,
    "Name" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "PrimaryColor" TEXT NULL,
    "SecondaryColor" TEXT NULL,
    CONSTRAINT "FK_Person_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL
);
CREATE TABLE "ReadingList" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_ReadingList" PRIMARY KEY AUTOINCREMENT,
    "AgeRating" INTEGER NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "DownloadUrl" TEXT NULL,
    "EndingMonth" INTEGER NOT NULL,
    "EndingYear" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LastSyncCheckUtc" TEXT NULL,
    "LastSyncedUtc" TEXT NULL,
    "NormalizedTitle" TEXT NOT NULL,
    "PrimaryColor" TEXT NULL,
    "Promoted" INTEGER NOT NULL,
    "Provider" INTEGER NOT NULL DEFAULT 0,
    "SecondaryColor" TEXT NULL,
    "ShaHash" TEXT NULL,
    "SourcePath" TEXT NULL,
    "StartingMonth" INTEGER NOT NULL,
    "StartingYear" INTEGER NOT NULL,
    "Summary" TEXT NULL,
    "Title" TEXT NOT NULL,
    "TotalItemsAtImport" INTEGER NOT NULL,
    CONSTRAINT "FK_ReadingList_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_ReadingList_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL
);
CREATE TABLE "Series" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Series" PRIMARY KEY AUTOINCREMENT,
    "AniListId" INTEGER NOT NULL,
    "AvgHoursToRead" REAL NOT NULL,
    "CbrId" INTEGER NOT NULL,
    "ComicVineId" TEXT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "DontMatch" INTEGER NOT NULL,
    "FolderPath" TEXT NULL,
    "Format" INTEGER NOT NULL,
    "HardcoverId" INTEGER NOT NULL,
    "IsBlacklisted" INTEGER NOT NULL,
    "IsStandAlone" INTEGER NOT NULL,
    "LastChapterAdded" TEXT NOT NULL,
    "LastChapterAddedUtc" TEXT NOT NULL,
    "LastFolderScanned" TEXT NOT NULL,
    "LastFolderScannedUtc" TEXT NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LibraryId" INTEGER NOT NULL,
    "LocalizedName" TEXT NULL,
    "LocalizedNameLocked" INTEGER NOT NULL,
    "LowestFolderPath" TEXT NULL,
    "MalId" INTEGER NOT NULL,
    "MangaBakaEditionId" TEXT NULL,
    "MangaBakaId" INTEGER NOT NULL,
    "MaxHoursToRead" INTEGER NOT NULL,
    "MetadataProviderOverride" INTEGER NULL,
    "MetronId" INTEGER NOT NULL,
    "MinHoursToRead" INTEGER NOT NULL,
    "Name" TEXT NULL,
    "NameLocked" INTEGER NOT NULL,
    "NormalizedLocalizedName" TEXT NULL,
    "NormalizedName" TEXT NULL,
    "NormalizedOriginalName" TEXT NULL,
    "OriginalName" TEXT NULL,
    "Pages" INTEGER NOT NULL,
    "PrimaryColor" TEXT NULL,
    "SecondaryColor" TEXT NULL,
    "SortName" TEXT NULL,
    "SortNameLocked" INTEGER NOT NULL,
    "WordCount" INTEGER NOT NULL,
    CONSTRAINT "FK_Series_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_Series_Library_LibraryId" FOREIGN KEY ("LibraryId") REFERENCES "Library" ("Id") ON DELETE CASCADE
);
CREATE TABLE "Volume" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Volume" PRIMARY KEY AUTOINCREMENT,
    "AniListId" INTEGER NOT NULL,
    "AvgHoursToRead" REAL NOT NULL,
    "CbrId" INTEGER NOT NULL,
    "ComicVineId" TEXT NULL,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "CoverImageLocked" INTEGER NOT NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "HardcoverId" INTEGER NOT NULL,
    "KPlusOverrides" TEXT NULL DEFAULT '[]',
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LookupName" TEXT NULL,
    "MalId" INTEGER NOT NULL,
    "MangaBakaId" INTEGER NOT NULL,
    "MaxHoursToRead" INTEGER NOT NULL,
    "MaxNumber" REAL NOT NULL,
    "MetronId" INTEGER NOT NULL,
    "MinHoursToRead" INTEGER NOT NULL,
    "MinNumber" REAL NOT NULL,
    "Name" TEXT NULL,
    "Number" INTEGER NOT NULL,
    "Pages" INTEGER NOT NULL,
    "PrimaryColor" TEXT NULL,
    "SecondaryColor" TEXT NULL,
    "SeriesId" INTEGER NOT NULL,
    "WordCount" INTEGER NOT NULL,
    CONSTRAINT "FK_Volume_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL,
    CONSTRAINT "FK_Volume_Series_SeriesId" FOREIGN KEY ("SeriesId") REFERENCES "Series" ("Id") ON DELETE CASCADE
);
CREATE TABLE "KoboSyncPoints" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_KoboSyncPoints" PRIMARY KEY AUTOINCREMENT,
    "ChapterIds" TEXT NOT NULL,
    "ChapterIndex" INTEGER NOT NULL,
    "ChapterPositions" TEXT NOT NULL DEFAULT '{}',
    "ChapterSyncTime" TEXT NOT NULL,
    "ClientDeviceId" INTEGER NULL,
    "CollectionsIds" TEXT NOT NULL,
    "CollectionsSyncTime" TEXT NOT NULL,
    "CollectionsSyncedUntilIndex" INTEGER NOT NULL,
    "KoboDeviceId" TEXT NOT NULL,
    "KoboStoreSyncToken" TEXT NULL,
    "OnDeckIds" TEXT NOT NULL,
    "ProgressSyncTime" TEXT NOT NULL,
    "ProgressSyncedUntilId" INTEGER NOT NULL,
    "ProgressSyncedUntilIndex" INTEGER NOT NULL,
    "ReadingListsIds" TEXT NOT NULL,
    "ReadingListsSyncTime" TEXT NOT NULL,
    "ReadingListsSyncedUntilIndex" INTEGER NOT NULL,
    "RemovedChapterIds" TEXT NOT NULL DEFAULT '[]',
    "UserId" INTEGER NOT NULL,
    CONSTRAINT "FK_KoboSyncPoints_AspNetUsers_UserId" FOREIGN KEY ("UserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_KoboSyncPoints_ClientDevice_ClientDeviceId" FOREIGN KEY ("ClientDeviceId") REFERENCES "ClientDevice" ("Id")
);
CREATE TABLE "AppUserPreferences" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_AppUserPreferences" PRIMARY KEY AUTOINCREMENT,
    "AllowAutomaticWebtoonReaderDetection" INTEGER NOT NULL DEFAULT 1,
    "AniListScrobblingEnabled" INTEGER NOT NULL DEFAULT 1,
    "AppUserId" INTEGER NOT NULL,
    "AutoCloseMenu" INTEGER NOT NULL,
    "BackgroundColor" TEXT NULL DEFAULT '#000000',
    "BlurUnreadSummaries" INTEGER NOT NULL,
    "BookReaderFontFamily" TEXT NULL,
    "BookReaderFontSize" INTEGER NOT NULL,
    "BookReaderHighlightSlots" TEXT NULL DEFAULT '[]',
    "BookReaderImmersiveMode" INTEGER NOT NULL,
    "BookReaderLayoutMode" INTEGER NOT NULL,
    "BookReaderLineSpacing" INTEGER NOT NULL,
    "BookReaderMargin" INTEGER NOT NULL,
    "BookReaderReadingDirection" INTEGER NOT NULL,
    "BookReaderTapToPaginate" INTEGER NOT NULL,
    "BookReaderWritingStyle" INTEGER NOT NULL DEFAULT 0,
    "BookThemeName" TEXT NULL DEFAULT 'Dark',
    "CollapseSeriesRelationships" INTEGER NOT NULL,
    "ColorScapeEnabled" INTEGER NOT NULL DEFAULT 1,
    "CustomKeyBinds" TEXT NULL DEFAULT '{}',
    "DataSaver" INTEGER NOT NULL,
    "EmulateBook" INTEGER NOT NULL,
    "GlobalPageLayoutMode" INTEGER NOT NULL DEFAULT 0,
    "KoboSyncPreferences" TEXT NULL DEFAULT '{"SyncItemLimit":100,"ForwardToKoboStore":true,"CreateOnDeckCollection":true,"LibrarySyncEnabled":false,"SyncLibraries":[],"ReadingListSyncEnabled":false,"SyncReadingLists":[],"CollectionSyncEnabled":false,"SyncCollections":[],"ManagedCollection":0,"HasManagedCollection":false}',
    "LayoutMode" INTEGER NOT NULL,
    "Locale" TEXT NOT NULL DEFAULT 'en',
    "NoTransitions" INTEGER NOT NULL,
    "OnDeckProgressDays" INTEGER NOT NULL DEFAULT 30,
    "OnDeckUpdateDays" INTEGER NOT NULL DEFAULT 7,
    "OpdsPreferences" TEXT NULL DEFAULT '{"EmbedProgressIndicator":true,"IncludeContinueFrom":true}',
    "PageSplitOption" INTEGER NOT NULL,
    "PdfScrollMode" INTEGER NOT NULL,
    "PdfSpreadMode" INTEGER NOT NULL,
    "PdfTheme" INTEGER NOT NULL,
    "PromptForDownloadSize" INTEGER NOT NULL,
    "PromptForRereadsAfter" INTEGER NOT NULL DEFAULT 30,
    "ReaderMode" INTEGER NOT NULL,
    "ReadingDirection" INTEGER NOT NULL,
    "ScalingOption" INTEGER NOT NULL,
    "ShareReviews" INTEGER NOT NULL,
    "ShowScreenHints" INTEGER NOT NULL,
    "SocialPreferences" TEXT NULL DEFAULT '{"ShareReviews":false,"ShareAnnotations":false,"ViewOtherAnnotations":false,"SocialLibraries":[],"SocialMaxAgeRating":-1,"SocialIncludeUnknowns":true,"ShareProfile":false}',
    "SwipeToPaginate" INTEGER NOT NULL,
    "ThemeId" INTEGER NULL,
    "WantToReadSync" INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT "FK_AppUserPreferences_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_AppUserPreferences_SiteTheme_ThemeId" FOREIGN KEY ("ThemeId") REFERENCES "SiteTheme" ("Id")
);
CREATE TABLE "KoboDeviceProfile" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_KoboDeviceProfile" PRIMARY KEY AUTOINCREMENT,
    "Preset" INTEGER NOT NULL,
    "ReadingDirectionOverride" INTEGER NULL,
    "Width" INTEGER NOT NULL,
    "Height" INTEGER NOT NULL,
    "IsGreyscale" INTEGER NOT NULL,
    "KoboModelId" TEXT NOT NULL,
    "KoboDeviceId" TEXT NOT NULL,
    "AppUserId" INTEGER NOT NULL,
    "ImageSteps_AllowUpscale" INTEGER NOT NULL,
    "ImageSteps_AutoContrast" INTEGER NOT NULL,
    "ImageSteps_BlackLevel" INTEGER NOT NULL,
    "ImageSteps_CropMargins" INTEGER NOT NULL,
    "ImageSteps_Gamma" REAL NULL,
    "ImageSteps_Quality" INTEGER NOT NULL,
    "ImageSteps_Spreads" INTEGER NOT NULL,
    CONSTRAINT "FK_KoboDeviceProfile_AspNetUsers_AppUserId" FOREIGN KEY ("AppUserId") REFERENCES "AspNetUsers" ("Id") ON DELETE CASCADE
);
CREATE TABLE "Library" (
    "Id" INTEGER NOT NULL CONSTRAINT "PK_Library" PRIMARY KEY AUTOINCREMENT,
    "AllowMetadataMatching" INTEGER NOT NULL DEFAULT 1,
    "AllowScrobbling" INTEGER NOT NULL DEFAULT 1,
    "CoverImage" TEXT NULL,
    "CoverImageFileId" INTEGER NULL,
    "Created" TEXT NOT NULL,
    "CreatedUtc" TEXT NOT NULL,
    "DefaultLanguage" TEXT NULL DEFAULT '',
    "EnableMetadata" INTEGER NOT NULL DEFAULT 1,
    "FolderWatchMode" INTEGER NOT NULL,
    "FolderWatchState" TEXT NOT NULL DEFAULT '{"Mounts":[],"Downgrade":null}',
    "IncludeInDashboard" INTEGER NOT NULL,
    "IncludeInRecommended" INTEGER NOT NULL,
    "IncludeInSearch" INTEGER NOT NULL,
    "InheritWebLinksFromFirstChapter" INTEGER NOT NULL,
    "LastModified" TEXT NOT NULL,
    "LastModifiedUtc" TEXT NOT NULL,
    "LastScanned" TEXT NOT NULL,
    "ManageCollections" INTEGER NOT NULL,
    "ManageReadingLists" INTEGER NOT NULL,
    "MetadataProvider" INTEGER NOT NULL,
    "Name" TEXT NULL,
    "PrimaryColor" TEXT NULL,
    "RemovePrefixForSortName" INTEGER NOT NULL,
    "ScanInfo" TEXT NOT NULL DEFAULT '{"Normal":null,"Forced":null,"LastOutcome":null,"LastOutcomeAtUtc":null}',
    "SecondaryColor" TEXT NULL,
    "Type" INTEGER NOT NULL,
    CONSTRAINT "FK_Library_ImageFile_CoverImageFileId" FOREIGN KEY ("CoverImageFileId") REFERENCES "ImageFile" ("Id") ON DELETE SET NULL
);
CREATE INDEX "IX_AspNetRoleClaims_RoleId" ON "AspNetRoleClaims" ("RoleId");
CREATE UNIQUE INDEX "RoleNameIndex" ON "AspNetRoles" ("NormalizedName");
CREATE INDEX "IX_AspNetUserClaims_UserId" ON "AspNetUserClaims" ("UserId");
CREATE INDEX "IX_AspNetUserLogins_UserId" ON "AspNetUserLogins" ("UserId");
CREATE INDEX "IX_AspNetUserRoles_RoleId" ON "AspNetUserRoles" ("RoleId");
CREATE INDEX "IX_AppUserLibrary_LibrariesId" ON "AppUserLibrary" ("LibrariesId");
CREATE INDEX "IX_MangaFile_ChapterId" ON "MangaFile" ("ChapterId");
CREATE INDEX "IX_CollectionTagSeriesMetadata_SeriesMetadatasId" ON "CollectionTagSeriesMetadata" ("SeriesMetadatasId");
CREATE UNIQUE INDEX "IX_SeriesMetadata_Id_SeriesId" ON "SeriesMetadata" ("Id", "SeriesId");
CREATE UNIQUE INDEX "IX_SeriesMetadata_SeriesId" ON "SeriesMetadata" ("SeriesId");
CREATE INDEX "IX_ReadingListItem_ChapterId" ON "ReadingListItem" ("ChapterId");
CREATE INDEX "IX_ReadingListItem_ReadingListId" ON "ReadingListItem" ("ReadingListId");
CREATE INDEX "IX_ReadingListItem_SeriesId" ON "ReadingListItem" ("SeriesId");
CREATE INDEX "IX_ReadingListItem_VolumeId" ON "ReadingListItem" ("VolumeId");
CREATE UNIQUE INDEX "IX_CollectionTag_Id_Promoted" ON "CollectionTag" ("Id", "Promoted");
CREATE INDEX "IX_GenreSeriesMetadata_SeriesMetadatasId" ON "GenreSeriesMetadata" ("SeriesMetadatasId");
CREATE INDEX "IX_ChapterTag_TagsId" ON "ChapterTag" ("TagsId");
CREATE INDEX "IX_SeriesMetadataTag_TagsId" ON "SeriesMetadataTag" ("TagsId");
CREATE INDEX "IX_ChapterGenre_GenresId" ON "ChapterGenre" ("GenresId");
CREATE INDEX "IX_Device_AppUserId" ON "Device" ("AppUserId");
CREATE INDEX "IX_SeriesRelation_SeriesId" ON "SeriesRelation" ("SeriesId");
CREATE INDEX "IX_SeriesRelation_TargetSeriesId" ON "SeriesRelation" ("TargetSeriesId");
CREATE UNIQUE INDEX "IX_Tag_NormalizedTitle" ON "Tag" ("NormalizedTitle");
CREATE UNIQUE INDEX "IX_Genre_NormalizedTitle" ON "Genre" ("NormalizedTitle");
CREATE INDEX "IX_AppUserProgresses_AppUserId" ON "AppUserProgresses" ("AppUserId");
CREATE INDEX "IX_AppUserProgresses_ChapterId" ON "AppUserProgresses" ("ChapterId");
CREATE INDEX "IX_AppUserProgresses_SeriesId" ON "AppUserProgresses" ("SeriesId");
CREATE INDEX "IX_ScrobbleHold_AppUserId" ON "ScrobbleHold" ("AppUserId");
CREATE INDEX "IX_ScrobbleHold_SeriesId" ON "ScrobbleHold" ("SeriesId");
CREATE INDEX "IX_AppUserOnDeckRemoval_AppUserId" ON "AppUserOnDeckRemoval" ("AppUserId");
CREATE INDEX "IX_AppUserOnDeckRemoval_SeriesId" ON "AppUserOnDeckRemoval" ("SeriesId");
CREATE INDEX "IX_AppUserTableOfContent_AppUserId" ON "AppUserTableOfContent" ("AppUserId");
CREATE INDEX "IX_AppUserTableOfContent_ChapterId" ON "AppUserTableOfContent" ("ChapterId");
CREATE INDEX "IX_AppUserTableOfContent_SeriesId" ON "AppUserTableOfContent" ("SeriesId");
CREATE INDEX "IX_AppUserSmartFilter_AppUserId" ON "AppUserSmartFilter" ("AppUserId");
CREATE INDEX "IX_AppUserDashboardStream_AppUserId" ON "AppUserDashboardStream" ("AppUserId");
CREATE INDEX "IX_AppUserDashboardStream_SmartFilterId" ON "AppUserDashboardStream" ("SmartFilterId");
CREATE INDEX "IX_AppUserDashboardStream_Visible" ON "AppUserDashboardStream" ("Visible");
CREATE INDEX "IX_AppUserExternalSource_AppUserId" ON "AppUserExternalSource" ("AppUserId");
CREATE INDEX "IX_AppUserSideNavStream_AppUserId" ON "AppUserSideNavStream" ("AppUserId");
CREATE INDEX "IX_AppUserSideNavStream_SmartFilterId" ON "AppUserSideNavStream" ("SmartFilterId");
CREATE INDEX "IX_AppUserSideNavStream_Visible" ON "AppUserSideNavStream" ("Visible");
CREATE INDEX "IX_LibraryFileTypeGroup_LibraryId" ON "LibraryFileTypeGroup" ("LibraryId");
CREATE INDEX "IX_LibraryExcludePattern_LibraryId" ON "LibraryExcludePattern" ("LibraryId");
CREATE INDEX "IX_ExternalRatingExternalSeriesMetadata_ExternalSeriesMetadatasId" ON "ExternalRatingExternalSeriesMetadata" ("ExternalSeriesMetadatasId");
CREATE INDEX "IX_ExternalRecommendationExternalSeriesMetadata_ExternalSeriesMetadatasId" ON "ExternalRecommendationExternalSeriesMetadata" ("ExternalSeriesMetadatasId");
CREATE INDEX "IX_ExternalReviewExternalSeriesMetadata_ExternalSeriesMetadatasId" ON "ExternalReviewExternalSeriesMetadata" ("ExternalSeriesMetadatasId");
CREATE UNIQUE INDEX "IX_ExternalSeriesMetadata_SeriesId" ON "ExternalSeriesMetadata" ("SeriesId");
CREATE INDEX "IX_AppUserWantToRead_AppUserId" ON "AppUserWantToRead" ("AppUserId");
CREATE INDEX "IX_AppUserWantToRead_SeriesId" ON "AppUserWantToRead" ("SeriesId");
CREATE INDEX "IX_SeriesBlacklist_SeriesId" ON "SeriesBlacklist" ("SeriesId");
CREATE INDEX "IX_ExternalRecommendation_SeriesId" ON "ExternalRecommendation" ("SeriesId");
CREATE INDEX "IX_AppUserCollectionSeries_ItemsId" ON "AppUserCollectionSeries" ("ItemsId");
CREATE INDEX "IX_ChapterPeople_PersonId" ON "ChapterPeople" ("PersonId");
CREATE INDEX "IX_SeriesMetadataPeople_PersonId" ON "SeriesMetadataPeople" ("PersonId");
CREATE INDEX "IX_EmailHistory_AppUserId" ON "EmailHistory" ("AppUserId");
CREATE INDEX "IX_EmailHistory_Sent_AppUserId_EmailTemplate_SendDate" ON "EmailHistory" ("Sent", "AppUserId", "EmailTemplate", "SendDate");
CREATE INDEX "IX_MetadataFieldMapping_MetadataSettingsId" ON "MetadataFieldMapping" ("MetadataSettingsId");
CREATE INDEX "IX_AppUserChapterRating_AppUserId" ON "AppUserChapterRating" ("AppUserId");
CREATE INDEX "IX_AppUserChapterRating_ChapterId" ON "AppUserChapterRating" ("ChapterId");
CREATE INDEX "IX_AppUserChapterRating_SeriesId" ON "AppUserChapterRating" ("SeriesId");
CREATE INDEX "IX_PersonAlias_PersonId" ON "PersonAlias" ("PersonId");
CREATE INDEX "IX_AppUserAnnotation_AppUserId" ON "AppUserAnnotation" ("AppUserId");
CREATE INDEX "IX_AppUserAnnotation_ChapterId" ON "AppUserAnnotation" ("ChapterId");
CREATE INDEX "IX_AppUserAnnotation_LibraryId" ON "AppUserAnnotation" ("LibraryId");
CREATE INDEX "IX_AppUserAnnotation_SeriesId" ON "AppUserAnnotation" ("SeriesId");
CREATE INDEX "IX_AppUserAuthKey_AppUserId" ON "AppUserAuthKey" ("AppUserId");
CREATE INDEX "IX_AppUserAuthKey_ExpiresAtUtc" ON "AppUserAuthKey" ("ExpiresAtUtc");
CREATE UNIQUE INDEX "IX_AppUserAuthKey_Key" ON "AppUserAuthKey" ("Key");
CREATE INDEX "IX_AppUserReadingSession_IsActive" ON "AppUserReadingSession" ("IsActive");
CREATE INDEX "IX_ClientDevice_AppUserId" ON "ClientDevice" ("AppUserId");
CREATE INDEX "IX_ClientDeviceHistory_DeviceId" ON "ClientDeviceHistory" ("DeviceId");
CREATE INDEX "IX_AppUserRating_AppUserId" ON "AppUserRating" ("AppUserId");
CREATE INDEX "IX_AppUserRating_SeriesId" ON "AppUserRating" ("SeriesId");
CREATE INDEX "IX_SeriesMetadata_AgeRating" ON "SeriesMetadata" ("AgeRating");
CREATE INDEX "IX_SeriesMetadata_SeriesId_AgeRating" ON "SeriesMetadata" ("SeriesId", "AgeRating");
CREATE INDEX "IX_MangaFile_FilePath" ON "MangaFile" ("FilePath");
CREATE INDEX "IX_ActivityData_StartTimeUtc_LibraryId" ON "AppUserReadingSessionActivityData" ("StartTimeUtc", "LibraryId");
CREATE INDEX "IX_AppUserReadingSessionActivityData_AppUserReadingSessionId" ON "AppUserReadingSessionActivityData" ("AppUserReadingSessionId");
CREATE INDEX "IX_AppUserReadingSessionActivityData_ChapterId" ON "AppUserReadingSessionActivityData" ("ChapterId");
CREATE INDEX "IX_AppUserReadingSessionActivityData_LibraryId" ON "AppUserReadingSessionActivityData" ("LibraryId");
CREATE INDEX "IX_AppUserReadingSessionActivityData_SeriesId" ON "AppUserReadingSessionActivityData" ("SeriesId");
CREATE INDEX "IX_AppUserReadingSessionActivityData_VolumeId" ON "AppUserReadingSessionActivityData" ("VolumeId");
CREATE INDEX "IX_AppUserReadingProfiles_AppUserId" ON "AppUserReadingProfiles" ("AppUserId");
CREATE INDEX "IX_AppUserReadingSession_AppUserId_IsActive" ON "AppUserReadingSession" ("AppUserId", "IsActive");
CREATE INDEX "IX_AppUserReadingSession_IsActive_LastModifiedUtc" ON "AppUserReadingSession" ("IsActive", "LastModifiedUtc");
CREATE INDEX "IX_ReadingListRemapRule_AppUserId" ON "ReadingListRemapRule" ("AppUserId");
CREATE INDEX "IX_ReadingListRemapRule_ChapterId" ON "ReadingListRemapRule" ("ChapterId");
CREATE INDEX "IX_ReadingListRemapRule_NormalizedCblSeriesName_IsGlobal_AppUserId" ON "ReadingListRemapRule" ("NormalizedCblSeriesName", "IsGlobal", "AppUserId");
CREATE INDEX "IX_ReadingListRemapRule_SeriesId" ON "ReadingListRemapRule" ("SeriesId");
CREATE INDEX "IX_ReadingListRemapRule_VolumeId" ON "ReadingListRemapRule" ("VolumeId");
CREATE INDEX "IX_ReadingListReadingListTag_TagsId" ON "ReadingListReadingListTag" ("TagsId");
CREATE UNIQUE INDEX "IX_ReadingListTag_NormalizedTitle" ON "ReadingListTag" ("NormalizedTitle");
CREATE INDEX "IX_AppUserReadingHistory_AppUserId_DateUtc" ON "AppUserReadingHistory" ("AppUserId", "DateUtc");
CREATE INDEX "IX_ScrobbleRuleHistory_AppUserId_SeriesId" ON "ScrobbleRuleHistory" ("AppUserId", "SeriesId");
CREATE INDEX "IX_ScrobbleRuleHistory_ChapterId" ON "ScrobbleRuleHistory" ("ChapterId");
CREATE INDEX "IX_ScrobbleRuleHistory_ScrobbleEventId" ON "ScrobbleRuleHistory" ("ScrobbleEventId");
CREATE INDEX "IX_ScrobbleRuleHistory_SeriesId" ON "ScrobbleRuleHistory" ("SeriesId");
CREATE UNIQUE INDEX "IX_ScrobbleRuleHistory_User_Provider_Rule_Series_Chapter" ON "ScrobbleRuleHistory" ("AppUserId", "Provider", "RuleKind", "SeriesId", "ChapterId");
CREATE INDEX "IX_KavitaPlusAuditLog_Category_CreatedUtc" ON "KavitaPlusAuditLogs" ("Category", "CreatedUtc");
CREATE INDEX "IX_KavitaPlusAuditLog_CreatedUtc" ON "KavitaPlusAuditLogs" ("CreatedUtc");
CREATE INDEX "IX_KavitaPlusAuditLog_SeriesId_CreatedUtc" ON "KavitaPlusAuditLogs" ("SeriesId", "CreatedUtc");
CREATE INDEX "IX_KavitaPlusAuditLog_SubjectType_SubjectId" ON "KavitaPlusAuditLogs" ("SubjectType", "SubjectId");
CREATE INDEX "IX_KavitaPlusAuditLog_UserId" ON "KavitaPlusAuditLogs" ("UserId");
CREATE INDEX "IX_KavitaPlusAuditLogs_ScrobbleErrorId" ON "KavitaPlusAuditLogs" ("ScrobbleErrorId");
CREATE INDEX "IX_ExternalReview_ChapterId" ON "ExternalReview" ("ChapterId");
CREATE INDEX "IX_ScrobbleError_ChapterId" ON "ScrobbleError" ("ChapterId");
CREATE INDEX "IX_ScrobbleError_ScrobbleEventId1" ON "ScrobbleError" ("ScrobbleEventId1");
CREATE INDEX "IX_ScrobbleError_SeriesId" ON "ScrobbleError" ("SeriesId");
CREATE INDEX "IX_ScrobbleEvent_AppUserId" ON "ScrobbleEvent" ("AppUserId");
CREATE INDEX "IX_ScrobbleEvent_ChapterId" ON "ScrobbleEvent" ("ChapterId");
CREATE INDEX "IX_ScrobbleEvent_LibraryId" ON "ScrobbleEvent" ("LibraryId");
CREATE INDEX "IX_ScrobbleEvent_SeriesId" ON "ScrobbleEvent" ("SeriesId");
CREATE INDEX "IX_MediaError_LibraryId" ON "MediaError" ("LibraryId");
CREATE INDEX "IX_MediaError_SeriesId" ON "MediaError" ("SeriesId");
CREATE INDEX "IX_FolderPath_LibraryId" ON "FolderPath" ("LibraryId");
CREATE UNIQUE INDEX "IX_ImageFile_FileName_Kind" ON "ImageFile" ("FileName", "Kind");
CREATE INDEX "IX_ImageFile_Kind_Key" ON "ImageFile" ("Kind", "Key");
CREATE INDEX "IX_ExternalRating_ChapterId" ON "ExternalRating" ("ChapterId");
CREATE INDEX "IX_AppUserBookmark_AppUserId_SeriesId" ON "AppUserBookmark" ("AppUserId", "SeriesId");
CREATE INDEX "IX_AppUserBookmark_ChapterId" ON "AppUserBookmark" ("ChapterId");
CREATE INDEX "IX_AppUserBookmark_ImageFileId" ON "AppUserBookmark" ("ImageFileId");
CREATE INDEX "IX_AppUserBookmark_SeriesId" ON "AppUserBookmark" ("SeriesId");
CREATE INDEX "IX_AppUserBookmark_VolumeId" ON "AppUserBookmark" ("VolumeId");
CREATE INDEX "IX_AppUserCollection_AppUserId" ON "AppUserCollection" ("AppUserId");
CREATE INDEX "IX_AppUserCollection_CoverImageFileId" ON "AppUserCollection" ("CoverImageFileId");
CREATE INDEX "EmailIndex" ON "AspNetUsers" ("NormalizedEmail");
CREATE INDEX "IX_AspNetUsers_CoverImageFileId" ON "AspNetUsers" ("CoverImageFileId");
CREATE UNIQUE INDEX "UserNameIndex" ON "AspNetUsers" ("NormalizedUserName");
CREATE INDEX "IX_Chapter_CoverImageFileId" ON "Chapter" ("CoverImageFileId");
CREATE INDEX "IX_Chapter_TitleName" ON "Chapter" ("TitleName");
CREATE INDEX "IX_Chapter_VolumeId" ON "Chapter" ("VolumeId");
CREATE INDEX "IX_Person_CoverImageFileId" ON "Person" ("CoverImageFileId");
CREATE INDEX "IX_ReadingList_AppUserId" ON "ReadingList" ("AppUserId");
CREATE INDEX "IX_ReadingList_CoverImageFileId" ON "ReadingList" ("CoverImageFileId");
CREATE INDEX "IX_Series_CoverImageFileId" ON "Series" ("CoverImageFileId");
CREATE INDEX "IX_Series_LibraryId" ON "Series" ("LibraryId");
CREATE INDEX "IX_Series_LibraryId_Format_NormalizedLocalizedName" ON "Series" ("LibraryId", "Format", "NormalizedLocalizedName");
CREATE INDEX "IX_Series_LibraryId_Format_NormalizedName" ON "Series" ("LibraryId", "Format", "NormalizedName");
CREATE INDEX "IX_Series_LibraryId_Format_NormalizedOriginalName" ON "Series" ("LibraryId", "Format", "NormalizedOriginalName");
CREATE INDEX "IX_Volume_CoverImageFileId" ON "Volume" ("CoverImageFileId");
CREATE INDEX "IX_Volume_SeriesId" ON "Volume" ("SeriesId");
CREATE INDEX "IX_KoboSyncPoints_ClientDeviceId" ON "KoboSyncPoints" ("ClientDeviceId");
CREATE INDEX "IX_KoboSyncPoints_UserId" ON "KoboSyncPoints" ("UserId");
CREATE UNIQUE INDEX "IX_AppUserPreferences_AppUserId" ON "AppUserPreferences" ("AppUserId");
CREATE INDEX "IX_AppUserPreferences_ThemeId" ON "AppUserPreferences" ("ThemeId");
CREATE UNIQUE INDEX "IX_KoboDeviceProfile_AppUserId_KoboDeviceId" ON "KoboDeviceProfile" ("AppUserId", "KoboDeviceId");
CREATE INDEX "IX_Library_CoverImageFileId" ON "Library" ("CoverImageFileId");
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201213205325_AddUser', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201215195007_AddedLibrary', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201218173135_ManyToManyLibraries', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201221141047_IdentityAdded', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201224155621_MiscCleanup', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20201229190216_SeriesAndVolumeEntities', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210101180935_AddedCoverImageToSeries', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210102165536_EntityTimestamps', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210102173326_VolumeNumberRefactor', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210103201043_RemoveUserIsAdmin', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210103230812_SeriesCoverImage', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210104011624_VolumeCoverImage', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210109205034_CacheMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210111231840_VolumePages', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210114214506_UserProgress', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210117180406_ReadStatusModifications', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210117181421_SeriesPages', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210119213837_AppUserRatingAndReviews', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210121180051_AddedServerSettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210121215532_ServerSettingsAdjustment', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210122165809_ServerSettingsChange', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210122172455_ServerSettingsPrimaryKey', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210128143348_SeriesVolumeChapterChange', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210128201832_MangaFileChapterRelationship', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210203164258_ServerSettingsKey', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210205220227_UserPreferences', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210207231256_SeriesNormalizedName', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210225150830_AddLocalizedName', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210315134028_SearchIndexAndProgressDates', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210322212724_MangaFileToPages', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210323213507_LastModifiedOnMangaFiles', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210330134414_IsSpecialOnChapters', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210419222000_BookReaderPreferences', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210419234652_BookReaderPreferencesFontSize', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210423132900_CustomChapterTitle', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210504184715_TapToPaginatePref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210509014029_SiteDarkModePreference', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210519215934_CollectionTag', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210528150353_CollectionCoverImage', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210530201541_CollectionSummary', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210603133957_BookReadingDirectionPref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210603212429_BookScrollIdProgress', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210622164318_NewUserPreferences', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210722223304_AddedSeriesFormat', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210809210326_BookmarkPages', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210813010210_CoverImageLockFieldsPart1', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210814215831_CoverImageLockedFieldsPart2', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210817152226_ProgressConcurencyCheck', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210826203258_userApiKey', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210901150310_ReadingLists', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210901200442_ReadingListsAdditions', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210902110705_ReadingListsExtraRealationships', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210906140845_ReadingListsChanges', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20210916142418_EntityImageRefactor', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211001113608_LastScannedLibrary', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211127200244_MetadataFoundation', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211129231007_RemoveChapterMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211130134642_GenreProvider', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211201230003_GenreTitle', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211205185207_MetadataAgeRating', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211206193225_AgeRatingAndReleaseDate', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211217013734_BookmarkRefactor', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211217180457_filteringChanges', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20211227180752_FullscreenPref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220107232822_ChapterMetadataOptimization', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220108200822_CountMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220108202027_PublicationStatus', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220215163317_SiteTheme', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220303205301_SeriesLockedFields', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220306155456_MangaReaderBackgroundAndLayoutMode', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220307153053_ScreenHints', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220410230540_SeriesLastChapterAddedAndReadingListNormalization', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220416211340_RemoveCustomIndex', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220421214448_SeriesRelations', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220425125505_ChangeCountToTotalCount', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220425131122_AddMaxCountToSeriesMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220508162841_BookReaderUpdate', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220513234708_BookReaderImmersiveMode', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220524172543_WordCount', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220610153822_TimeEstimateInDB', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220613131125_RenamedBookReaderLayoutMode', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220613131302_GlobalPageLayoutModeUserSetting', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220615190640_LastFileAnalysis', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220625215526_BlurUnreadSummaries', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220712161611_PromptForDownloadSizeUserOption', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220717145254_UserConfirmationLink', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220728193758_WantToReadList', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220802222910_BookmarkHasDate', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220814134725_MangaFileCreatedDate', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220817173731_SeriesFolder', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220819223212_NormalizedLocalizedName', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220921023455_DeviceSupport', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20220926145902_AddNoTransitions', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221006013956_ReleaseYearOnSeriesEdit', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221009172653_ReadingListAgeRating', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221009211237_UserAgeRating', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221017131711_IncludeUnknowns', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221115021908_SeriesRelationChange', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221118131123_ExtendedLibrarySettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221126133824_FileLengthAndExtension', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221128230726_UserProgressLibraryId', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20221212215914_EmulateBookPref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230111014852_YearlyStats', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230129210741_SwipeToPaginatePref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230130210252_AutoCollections', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230202182602_ReadingListFields', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230203112022_RemoveExternalFromTagAndGenre', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230210153842_UtcTimes', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230220203128_CollapseSeriesRelationships', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230304202540_BookWritingStylePref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230310142630_MoveCollapseSeriesToUserPref', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230313125914_ReadingListDateRange', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230316123908_SecurityEvent', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230316233133_RemoveSecurityEvent', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230415123449_ManageReadingListOnLibrary', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230505124430_MediaError', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230511165427_WebLinksForChapter', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230511183339_WebLinksForSeries', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230512004545_ChapterISBN', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230527215722_LicenseAndScrobble', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230601172306_ScrobbleErrors', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230612154313_ScrobbleEventProcessed', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230615133219_ReviewTaglineAndOptInShares', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230618150728_ScrobbleHolds', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230621211421_RemoveUserLicense', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230623192231_ScrobbleReview', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230715125951_OnDeckRemoval', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230719173458_PersonalToC', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230725133536_ChangeRatingScale', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230727175518_AddLocaleOnPrefs', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230904184205_SmartFilters', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20230908190713_DashboardStream', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20231013194957_SideNavStreamAndExternalSource', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20231113215006_LibraryFileTypes', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20231117234829_LibraryExcludePatterns', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240121223643_ExternalSeriesMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240128153433_VolumeMinMaxNumbers', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240130190617_WantToReadFix', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240204141206_BlackListSeries', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240205184724_ScrobbleEventError', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240209224347_DBTweaks', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240214232436_ChapterNumber', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240216000223_MangaFileNameTemp', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240222125420_ChapterIssueSort', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240225235816_VolumeLookupName', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240309140117_SeriesImprints', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240313112552_SeriesLowestFolderPath', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240314194402_TeamsAndLocations', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240321173812_UserMalToken', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240328130057_PdfSettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240331172900_UserBasedCollections', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240418163829_ChapterSortOrderLock', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240503120147_SmartCollectionFields', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240510134030_SiteThemeFields', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240704144224_PersonFields', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240808100353_CoverPrimaryColors', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240811154857_ChapterMetadataLocks', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240813194728_VolumeCoverLocked', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20240917180034_AvgReadingTimeFloat', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20241011143144_PeopleOverhaulPart1', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20241011152321_PeopleOverhaulPart2', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20241011172428_PeopleOverhaulPart3', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250105180131_SeriesDontMatchAndBlacklist', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250109173537_EmailHistory', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250202163454_KavitaPlusUserAndMetadataSettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250208200843_MoreMetadtaSettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250328125012_AutomaticWebtoonReaderMode', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250408222330_ScrobbleGenerationDbCapture', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250415194829_KavitaPlusCBR', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250429150140_ChapterRatingAndReviews', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250507221026_PersonAliases', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250519151126_KoreaderHash', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250601200056_ReadingProfiles', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250610210618_AppUserReadingProfileDisableWidthOverrideBreakPoint', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250620215058_EnableMetadataLibrary', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250626162548_TrackKavitaPlusMetadata', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250629153840_LibraryRemoveSortPrefix', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250727185204_AddEnableExtendedMetadataProcessing', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250802103258_OpenIDConnect', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250820150458_BookAnnotations', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250919114119_ColorScapeSetting', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250920212509_CustomEpubFonts', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250921211542_EpubPageCalcMethod', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250924142016_AddAnnotationsHtmlContent', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20250928181727_RemoveEpubPageCalc', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251003110154_SocialAnnotations', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251009150922_DataSaverUserSetting', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251023205956_SeriesInheritWebLinksFromFirstChapter', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251026234845_LibraryDefaultLanguageCustomKeyBinds', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251101152738_OpdsSettings', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251207204514_StatsRevampPartOne', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251210145923_BookmarkRelationshipAndSearchIndex', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251218200802_ReadingSessionFormatAndIndecies', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251224133055_AddDataProtectionKeys', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20251229144718_AddDeviceIdsToReadingProfiles', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260109144351_ReadingSessionIndex', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260110164419_AppUserAuthKeyUtcMissing', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260112165908_ReadingHistoryChanges', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260313194040_ExternalMetadataIdsForEntities', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260319173926_AddReadingSessionGeneratedMarker', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260321155910_ReadingListSyncAndRemapRules', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260331171323_AddDisableBookmarkIcon', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260407164550_ReadingListTags', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260415002316_AddEpubFontFamilyDetails', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260418121349_SmartFilterEntityType', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260429121159_AppUserReadingHistoryIndexChange', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260502195543_MoreExternalMetadataIds', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260520121345_KavitaPlusAuditLog', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260602183131_ScrobbleRework', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260603195056_ScrobbleRuleHistory', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260612133601_AddMetadataProvider', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260623102348_MatchRework', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260624141942_ExternalRecEnhancements', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260702161747_ExternalRecAgeRating', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260721200907_AddEditionsVolumeCoverAndSeriesNameLock', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260806183424_SeriesNameLanguagePriority', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260812190751_KPlusTagAndAgeRatingFilters', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260818215926_ScrobbleErrorRework', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260818224653_AddSeriesMetadataProviderOverride', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260911071900_MigrateOnDeckSettingsToUserPreferences', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260920163902_ChapterFkCascade', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20260923094214_AddMissingUserPreferenceDefaults', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261010202733_ScannerAndMediaErrors', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261022162304_LibraryFolderWatching', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261101092313_KoboSyncChanges', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261107134223_TrackDeviceIdForKoboSyncPoint', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261114171050_KoboAnnotationsAndBetterSync', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261120204102_ManagedImageStore', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261201193431_KoboClientDeviceAndOnDeckSync', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261202225910_KoboDeviceProfiles', '10.0.16');
INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES ('20261206132230_LibraryScanOutcome', '10.0.16');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (1, '0.9.2.0', 'MigrateUserLibrarySideNavStream', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (2, '0.9.2.0', 'MigrateSmartFilterEncoding', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (3, '0.9.2.0', 'MigrateLibrariesToHaveAllFileTypes', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (4, '0.9.2.0', 'MigrateVolumeNumber', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (5, '0.9.2.0', 'MigrateWantToReadImport', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (6, '0.9.2.0', 'MigrateClearNightlyExternalSeriesRecords', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (7, '0.9.2.0', 'MigrateVolumeLookupName', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (8, '0.9.2.0', 'MigrateChapterNumber', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (9, '0.9.2.0', 'MigrateProgressExport', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (10, '0.9.2.0', 'ManualMigrateMixedSpecials', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (11, '0.9.2.0', 'MigrateLooseLeafChapters', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (12, '0.9.2.0', 'MigrateChapterFields', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (13, '0.9.2.0', 'MigrateChapterRange', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (14, '0.9.2.0', 'MigrateMangaFilePath', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (15, '0.9.2.0', 'MigrateLowestSeriesFolderPath', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (16, '0.9.2.0', 'ManualMigrateThemeDescription', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (17, '0.9.2.0', 'MigrateInitialInstallData', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (18, '0.9.2.0', 'MigrateSeriesLowestFolderPath', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (19, '0.9.2.0', 'MigrateLowestSeriesFolderPath2', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (20, '0.9.2.0', 'MigrateDuplicateDarkTheme', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (21, '0.9.2.0', 'ManualMigrateUnscrobbleBookLibraries', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (22, '0.9.2.0', 'ManualMigrateBlacklistTableToSeries', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (23, '0.9.2.0', 'ManualMigrateInvalidBlacklistSeries', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (24, '0.9.2.0', 'ManualMigrateScrobbleErrors', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (25, '0.9.2.0', 'ManualMigrateNeedsManualMatch', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (26, '0.9.2.0', 'MigrateProgressExportForV085', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (27, '0.9.2.0', 'ManualMigrateScrobbleSpecials', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (28, '0.9.2.0', 'ManualMigrateScrobbleEventGen', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (29, '0.9.2.0', 'ManualMigrateReadingProfiles', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (30, '0.9.2.0', 'ManualMigrateEnableMetadataMatchingDefault', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (31, '0.9.2.0', 'ManualMigrateBookReadingProgress', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (32, '0.9.2.0', 'MigrateBadKoreaderProgress', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (33, '0.9.2.0', 'MigrateProgressToReadingSessions', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (34, '0.9.2.0', 'MigrateMissingCreatedUtcDate', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (35, '0.9.2.0', 'MigrateTotalReads', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (36, '0.9.2.0', 'MigrateToAuthKeys', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (37, '0.9.2.0', 'MigrateMissingAppUserRatingDateColumns', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (38, '0.9.2.0', 'MigrateFormatToActivityDataV2', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (39, '0.9.2.0', 'MigrateIncorrectUtcTimes', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (40, '0.9.2.0', 'ManualMigrateEnsureNoReadOnlyAdmins', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (41, '0.9.2.0', 'ManualMigrationRemoveMoreInGenreStream', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (42, '0.9.2.0', 'ManualMigrateSmartFilterEntityTypeBackfill', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (43, '0.9.2.0', 'ManualMigrateEpubFontFamilyDetailsBackfill', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (44, '0.9.2.0', 'ManualMigrationScrobbleRework', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (45, '0.9.2.0', 'ManualMigrationKavitaScrobbleProviders', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (46, '0.9.2.0', 'ManualMigrationMetadataProvider', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (47, '0.9.2.0', 'ManualMigrationOAuthMigration', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (48, '0.9.2.0', 'ManualMigrateRelationshipAuditHistory', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (49, '0.9.2.0', 'ManualMigrationSetDefaultMetadataProvidersForLibrary', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (50, '0.9.2.0', 'ManualMigrationMetadataSettingFieldRenumber', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (51, '0.9.2.0', 'ManualMigrateOriginalNameBackfill', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (52, '0.9.2.0', 'ManualMigrateNormalizedOriginalNameBackfill', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (53, '0.9.2.0', 'ManualMigrateLastReadDates', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (54, '0.9.2.0', 'ManualMigrateVersionCacheFiles', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (55, '0.9.2.0', 'ManualMigrationExternalSeriesMetadataIds', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (56, '0.9.2.0', 'ManualMigrationCorrectAuditStatus', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (57, '0.9.2.0', 'ManualMigrateCoverImageSettings', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (58, '0.9.2.0', 'ManualMigrateBreakpointMapping', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (59, '0.9.2.0', 'ManualMigrationUnassignDefaultReadingProfile', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (60, '0.9.2.0', 'ManualMigrateOnDeckSettings', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (61, '0.9.2.0', 'ManualMigrationFixInvalidOnDeckSettings', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (62, '0.9.2.0', 'ManualMigrationClearRootLowestFolderPath', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (63, '0.9.2.0', 'ManualMigrateRemoveLegacyGithubCaches', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (64, '0.9.2.0', 'ManualMigrationBackfillKoboAnnotationIds', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (65, '0.9.2.0', 'ManualMigrateImageFileBackfill', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (66, '0.9.2.0', 'ManualMigrateCompositeCovers', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (67, '0.9.2.0', 'ManualMigrationNullOutIHasCoverFields', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (68, '0.9.2.0', 'ManualMigrateNormalizePaths', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (69, '0.9.2.0', 'ManualMigrationEnsureKoboSyncKey', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (70, '0.9.2.0', 'ManualMigrationClearScrobbleErrors', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (71, '0.9.2.0', 'ManualMigrateClientDeviceTypes', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (72, '0.9.2.0', 'ManualMigrateKoboFixedLayoutReannounce', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (73, '0.9.2.0', 'ManualMigrateNormalizedUsername', '0001-01-01 00:00:00');
INSERT INTO "ManualMigrationHistory" ("Id", "ProductVersion", "Name", "RanAt") VALUES (74, '0.9.2.0', 'ManualMigrateImageFileBackfillPart2', '0001-01-01 00:00:00');
