using SixLabors.Fonts;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Drawing;
using SixLabors.ImageSharp.Drawing.Processing;
using SixLabors.ImageSharp.PixelFormats;
using SixLabors.ImageSharp.Processing;

namespace DotNetExtensions.ImageGeneration
{
    public sealed class AvatarGenerator
    {
        public AvatarSize Size { get; init; }
        public AvatarFont Font { get; init; }

        public AvatarGenerator(AvatarSize size, AvatarFont font)
        {
            this.Size = size;
            this.Font = font;

            this.EnsureValidState();
        }

        /// <summary>
        /// Permette di creare un avatar della dimensione specificata con le inziali passate
        /// </summary>
        public Image CreateAvatarByInitials(string initials, AvatarColor backgroundColor, AvatarColor textColor)
        {
            if (initials.Length != 2)
            {
                throw new ArgumentOutOfRangeException($"{nameof(initials)} lenght can be only 2 char.");
            }

            Image image = new Image<Rgba32>(this.Size.WidthInPixel, this.Size.HeightInPixel);

            // Imposta tutto lo sfondo trasparente per l'immagine
            image.Mutate(x => x.BackgroundColor(Color.Transparent));

            // Usa la metà della larghezza perché ci si basa sul fatto che sia un quadrato la base
            var halfSize = this.Size.WidthInPixel / 2;
            // Calcola il centro dell'immagine
            var imageCenterPoint = new PointF(x: halfSize, y: halfSize);

            DrawCircleAvatar(backgroundColor, image, halfSize, imageCenterPoint);

            FontCollection fontCollection = new();
            var fontFamily = fontCollection.Add(path: this.Font.FontPath);
            var font = fontFamily.CreateFont(this.Font.SizeInPixel, FontStyle.Bold);

            // Misura il testo delle iniziali così da poterlo centrare rispetto all'immagine
            DrawInitials(initials, this.Size.WidthInPixel, this.Size.HeightInPixel, textColor, image, font);

            return image;
        }

        private static void DrawInitials(string initials, float imageWidth, float imageHeight, AvatarColor textColor, Image image, Font font)
        {
            var fontSize = TextMeasurer.MeasureAdvance(initials, new TextOptions(font));

            var pointText = new PointF(
                x: CalculateCenterPosition(imageWidth, fontSize.Width),
                y: CalculateCenterPosition(imageHeight, fontSize.Height));

            image.Mutate(x =>
                x.DrawText(text: initials, font, color: Color.ParseHex(textColor.HexadecimalColorCode), location: pointText));
        }

        private static void DrawCircleAvatar(AvatarColor backgroundColor, Image image, int halfSize, PointF imageCenterPoint)
        {
            var avatarCicle = new EllipsePolygon(location: imageCenterPoint, radius: halfSize);
            image.Mutate(x => x.Fill(new SolidBrush(Color.ParseHex(backgroundColor.HexadecimalColorCode)), avatarCicle));
        }

        /// <summary>
        /// Permette di calcolare la misura corretta per posizionare centrato un
        /// elemento figlio dentro ad un contenitore
        /// </summary>
        private static float CalculateCenterPosition(float containerSize, float childSize)
            => (containerSize / 2) - (childSize / 2);

        private void EnsureValidState()
        {
            if (this.Size is null)
            {
                throw new ArgumentNullException();
            }

            if (this.Size.HeightInPixel != this.Size.WidthInPixel)
            {
                throw new Exception("Height and width must have the same value. The avatar is on a square base.");
            }

            if (this.Font is null)
            {
                throw new ArgumentNullException();
            }

            if (this.Size.HeightInPixel < this.Font.SizeInPixel)
            {
                throw new Exception("Font size must be smaller than the avatar size.");
            }
        }
    }
}