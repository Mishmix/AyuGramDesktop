// This is the source code of AyuGram for Desktop.
//
// We do not and cannot prevent the use of our code,
// but be respectful and credit the original author.
//
// Copyright @Radolyn, 2026
#include "ayu/ui/components/saved_music.h"

#include "ayu/ui/utils/color_utils.h"
#include "ayu/ui/utils/itunes_search.h"
#include "ayu/ui/utils/palette.h"
#include "base/binary_guard.h"
#include "data/data_document.h"
#include "data/data_document_media.h"
#include "data/data_file_origin.h"
#include "main/main_session.h"
#include "main/main_session_settings.h"
#include "ui/image/image.h"

namespace Info::Profile {
namespace {

QRgb AdjustHsl(QRgb color, float luminance, float saturation = -1.0f) {
	auto hsl = Ayu::Ui::ColorUtils::colorToHSL(color);

	if (saturation > 0.0f) {
		hsl[1] = std::min(hsl[1] * saturation, 1.0f);
	}

	hsl[2] = std::min(hsl[2] * luminance, 1.0f);

	return Ayu::Ui::ColorUtils::HSLToRGB(hsl);
}

QRgb BlendARGB(QRgb color1, QRgb color2, float ratio) {
	const auto inverseRatio = 1.0f - ratio;
	const auto r = static_cast<int>(qRed(color1) * inverseRatio + qRed(color2) * ratio);
	const auto g = static_cast<int>(qGreen(color1) * inverseRatio + qGreen(color2) * ratio);
	const auto b = static_cast<int>(qBlue(color1) * inverseRatio + qBlue(color2) * ratio);
	const auto a = static_cast<int>(qAlpha(color1) * inverseRatio + qAlpha(color2) * ratio);
	return qRgba(r, g, b, a);
}

std::optional<QRgb> ExtractColorFromCover(const QImage &cover) {
	const auto palette = Ayu::Ui::Palette::from(cover).generate();

	const auto *swatch = palette.darkVibrantSwatch();
	if (!swatch) {
		swatch = palette.mutedSwatch();
	}
	if (!swatch) {
		swatch = palette.darkMutedSwatch();
	}
	if (!swatch) {
		swatch = palette.dominantSwatch();
	}

	if (!swatch) {
		return std::nullopt;
	}

	const auto extractedColor = swatch->rgb();

	constexpr auto whiteColor = qRgb(255, 255, 255);
	const auto contrast = Ayu::Ui::ColorUtils::calculateContrast(whiteColor, extractedColor);

	auto adjustedColor = extractedColor;
	if (contrast > 15.0f) {
		adjustedColor = AdjustHsl(extractedColor, 2.0f);
	} else if (contrast < 10.0f) {
		adjustedColor = AdjustHsl(extractedColor, 0.5f);
	}

	if (Ayu::Ui::ColorUtils::calculateContrast(whiteColor, adjustedColor) < 3.0f) {
		adjustedColor = BlendARGB(adjustedColor, qRgb(0, 0, 0), 0.3f);
	}

	return adjustedColor;
}

} // namespace

rpl::producer<AyuMusicCover> LoadAyuMusicCover(
		not_null<DocumentData*> document,
		FullMsgId msgId,
		QString performer,
		QString title,
		int size) {
	return [=](auto consumer) {
		auto lifetime = rpl::lifetime();
		const auto active = lifetime.make_state<base::binary_guard>();
		const auto load = [=](QImage image) {
			crl::async([
				=,
				image = std::move(image),
				guard = active->make_guard()
			]() mutable {
				if (!guard) {
					return;
				}
				if (image.isNull()) {
					image = Ayu::Ui::Itunes::FetchCover(performer, title, size);
				}
				auto result = AyuMusicCover();
				if (!image.isNull()) {
					if (const auto bg = ExtractColorFromCover(image)) {
						result.background = QColor::fromRgb(*bg);
					}
					const auto side = std::min(image.width(), image.height());
					result.image = image.copy(
						(image.width() - side) / 2,
						(image.height() - side) / 2,
						side,
						side).scaled(size, size, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
				}
				crl::on_main(std::move(guard), [
					consumer,
					result = std::move(result)
				]() mutable {
					consumer.put_next(std::move(result));
					consumer.put_done();
				});
			});
		};
		const auto media = document->createMediaView();
		const auto &settings = document->session().settings().autoDownload();
		if (!media->thumbnail()
			&& document->isSongWithCover()
			&& settings.shouldDownload(
				Data::AutoDownload::Source::User,
				Data::AutoDownload::Type::File,
				document->size)) {
			media->thumbnailWanted(Data::FileOrigin(msgId));
			if (!media->thumbnail()) {
				document->session().downloaderTaskFinished(
				) | rpl::filter([=] {
					return media->thumbnail() != nullptr;
				}) | rpl::take(1) | rpl::on_next([=] {
					load(media->thumbnail()->original());
				}, lifetime);
				return lifetime;
			}
		}
		const auto image = media->thumbnail();
		load(image ? image->original() : QImage());
		return lifetime;
	};
}

} // namespace Info::Profile
