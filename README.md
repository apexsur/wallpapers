# Wallpapers

Wallpapers of [apex.sur](https://github.com/apexsur), made in [Harpia](https://apexsur.github.io/harpia/), our design
language. The five stars are the Southern Cross.

![The six designs](preview.jpg)

| | | Download | With the logo |
|---|---|---|---|
| **Cruz** | The logo: black drops on white | [Phone](phone/cruz-phone-1440x3120.jpg) · [16:9](monitor-16x9/cruz-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/cruz-mac-16x10-3840x2400.jpg) |  |
| **Eclipse** | Five black discs with light behind them | [Phone](phone/eclipse-phone-1440x3120.jpg) · [16:9](monitor-16x9/eclipse-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/eclipse-mac-16x10-3840x2400.jpg) |  |
| **Rocío** | Drops of water over a sunrise | [Phone](phone/rocio-phone-1440x3120.jpg) · [16:9](monitor-16x9/rocio-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/rocio-mac-16x10-3840x2400.jpg) |  |
| **Ápice** | Steel plates turning up to a peak | [Phone](phone/apice-phone-1440x3120.jpg) · [16:9](monitor-16x9/apice-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/apice-mac-16x10-3840x2400.jpg) | [Phone](phone/apice-logo-phone-1440x3120.jpg) · [16:9](monitor-16x9/apice-logo-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/apice-logo-mac-16x10-3840x2400.jpg) |
| **Estelas** | Star trails around the south | [Phone](phone/estelas-phone-1440x3120.jpg) · [16:9](monitor-16x9/estelas-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/estelas-mac-16x10-3840x2400.jpg) | [Phone](phone/estelas-logo-phone-1440x3120.jpg) · [16:9](monitor-16x9/estelas-logo-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/estelas-logo-mac-16x10-3840x2400.jpg) |
| **Sur** | South America with the south on top (stylised, not an exact map) | [Phone](phone/sur-phone-1440x3120.jpg) · [16:9](monitor-16x9/sur-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/sur-mac-16x10-3840x2400.jpg) | [Phone](phone/sur-logo-phone-1440x3120.jpg) · [16:9](monitor-16x9/sur-logo-monitor-16x9-3840x2160.jpg) · [16:10](mac-16x10/sur-logo-mac-16x10-3840x2400.jpg) |

Phones get 1440 × 3120, 16:9 monitors 3840 × 2160, and 16:10 Macs 3840 × 2400. On a MacBook with a notch, macOS trims
a little off the sides.

## Render them yourself

On a Mac with Xcode's command line tools and ImageMagick:

```sh
source/full.sh              # all six
LOGO=1 source/full.sh sur   # one, with the logo
```

They land in `source/out`. Each design is a scene in `source/org.metal`.

## License

[AGPL-3.0-or-later](LICENSE)
