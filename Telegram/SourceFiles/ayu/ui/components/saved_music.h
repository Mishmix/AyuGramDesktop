// This is the source code of AyuGram for Desktop.
//
// We do not and cannot prevent the use of our code,
// but be respectful and credit the original author.
//
// Copyright @Radolyn, 2026
#pragma once

#include <QtGui/QColor>
#include <QtGui/QImage>

class DocumentData;

namespace Info::Profile {

struct AyuMusicCover {
	QImage image;
	std::optional<QColor> background;
};

[[nodiscard]] rpl::producer<AyuMusicCover> LoadAyuMusicCover(
	not_null<DocumentData*> document,
	FullMsgId msgId,
	QString performer,
	QString title,
	int size);

} // namespace Info::Profile
