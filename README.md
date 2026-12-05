# How to use
- Click and drag the mouse left and right to change the hue. 
- Use the up and down arrow keys to change the value of saturation that is highlighted.
- Use G to toggle the gamut border.
- Use O to toggle gamut clipping, which when off will draw colours that are outside of the possible gamut of the RGB screen*. Note: not very performant right now.


# What is this?
"The Munsell color system is a color space that specifies colors based on three properties of color: hue (basic color), value (lightness), and chroma (color intensity)." [Wikipedia](https://en.wikipedia.org/wiki/Munsell_color_system)

By holding hue constant, we can take a 2D slice of the colour space, which is what is visualized here. The x axis is chroma, low to high going left to right. The y axis is value (lightness perceived lightness) low to high going bottom to top. This program illustrates how chroma peaks at different intensities and value levels for different hues. For example, yellow is a "bright" colour, so pure (as in rgb(255, 255, 0)) yellow has a peak chroma at a much higher value than blue which is more "dark." Additionally, motivated by how saturation is often confused and even taught as the same as chroma, there are also two lines marking a linear band of colours that have the same (very close) saturation, which can hopefully give a better idea of what saturation actually is and how it differs from chroma. 

This program uses the [Oklab colour space](https://bottosson.github.io/posts/oklab/). It uses the matrices in the article to do the colour conversions. 

*When trying to draw with colour components that are above 255 or below 0, Processing will just clamp the values in the valid range. However, the other two colour channels will continue to rise or fall, and in the end it can lead to some pretty fun looking patterns, especially as you scroll through the hues. 

# Screenshots

![Image1](Assets/example1.png)
![Image2](Assets/example2.png)
![Image3](Assets/example3.png)
