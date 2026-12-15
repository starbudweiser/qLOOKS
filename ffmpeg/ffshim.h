// Pont C → Swift pour le FFmpeg réduit (voir ffmpeg/build_ffmpeg.sh).
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libswscale/swscale.h>
#include <libavutil/imgutils.h>
#include <libavutil/pixdesc.h>
#include <zstd.h>   // .blend compressés (voir zstd/build_zstd.sh)
