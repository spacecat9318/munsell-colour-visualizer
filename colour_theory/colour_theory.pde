int resX = 300;
int resY = 300;

float hue = 0;
float saturationLine = 0.1;
boolean drawSaturationLine = true;
boolean drawOutOfGamut = false;
boolean drawGamutBorder = true;

void setup() {
  size(1000, 800);
  stroke(color(0, 255, 0));
  textSize(16);
  textAlign(LEFT, TOP);
  noSmooth();
}

void mouseDragged() {
    hue = (mouseX / (float) width) * TWO_PI;
}

void keyPressed() {
    if(keyCode == UP && saturationLine < 1) {
        saturationLine += 0.01;
    }
    else if(keyCode == DOWN && saturationLine > 0.01) {
        saturationLine -= 0.01;
    }
    else if (key == 's' || key == 'S') {
        drawSaturationLine = !drawSaturationLine;
    }
    else if(key == 'g' || key == 'G') {
        drawGamutBorder = !drawGamutBorder;
    }
    else if(key == 'o' || key == 'O') {
        drawOutOfGamut = !drawOutOfGamut;
    }
}

void draw() {
    background(128);

    //int t = millis();

    pushMatrix();
    translate(50, height - 50);
    scale(1, -1);
    scale(2);

    drawMunsell(hue, saturationLine, 1.5);
    
    if(drawGamutBorder){
        drawGamutBorder(1.5);
    }

    popMatrix();

    //int dt = millis() - t;
    //println("Completed in " + dt + "ms");

    fill(0);

    text(
        "Hue: " + hue + "/6.28" + 
        "\nMark saturation line: " + (drawSaturationLine ? round(100 * saturationLine) / 100f : "Hidden") + 
        "\nGamut border: " + drawGamutBorder + 
        "\nGamut clipping: " + !drawOutOfGamut, 
        50, 50
    );

    text(
        "Drag mouse left and right: change hue" +
        "\nUp and down arrows: change marked saturation band" + 
        "\nG: toggle gamut border" + 
        "\nO: toggle gamut clipping", 
        250, 50
    );

    color hovered = get(mouseX, mouseY);
    text("Colour: rgb(" + (int) red(hovered) + ", " + (int) green(hovered) + ", " + (int) blue(hovered) + ")", width - 280, 50);
    fill(hovered);
    rect(width - 100, 50, 50, 50);
}

int[] gamutVertices = new int[resY];

void drawMunsell(float hue, float saturationLine, float scaleX) {
    // 0 <= hue < 2pi
    // 0 <= saturationLine <= 1

    // I use the Oklab colour space, and the following math stuffs are from https://bottosson.github.io/posts/oklab/

    noStroke();
    strokeWeight(1);

    float L;
    float chroma;
    for(int lightnessY = 0; lightnessY < resY; lightnessY++) {
        L = lightnessY / (float) resY;
        boolean passedMaxChroma = false;
        for(int chromaX = 0; chromaX < resX; chromaX++) {
            chroma = chromaX / (float) resX;

            // (L, C, H) to (L, a, b) 
            float a = chroma * cos(hue);
            float b = chroma * sin(hue);

            // to linear (l, m, s)
            float l = pow(L + 0.3963377774f * a + 0.2158037573f * b, 3);
            float m = pow(L - 0.1055613458f * a - 0.0638541728f * b, 3);
            float s = pow(L - 0.0894841775f * a - 1.2914855480f * b, 3);

            // to linear (r, g, b)
            float rLin = +4.0767416621f * l - 3.3077115913f * m + 0.2309699292f * s;
            float gLin = -1.2684380046f * l + 2.6097574011f * m - 0.3413193965f * s;
            float bLin = -0.0041960863f * l - 0.7034186147f * m + 1.7076147010f * s;

            fill(color(255 * rLin, 255 * gLin, 255 * bLin));
            rect(scaleX * chromaX, lightnessY, scaleX, 1);

            // gamut clipping
            if(
                passedMaxChroma == false &&
                (rLin < 0 || rLin > 1 || 
                gLin < 0 || gLin > 1 || 
                bLin < 0 || bLin > 1)
                
            ) {
                if(drawGamutBorder) {
                    gamutVertices[lightnessY] = chromaX;
                }
                
                passedMaxChroma = true;
                if(drawOutOfGamut){
                    continue;
                } 
                else {
                    break;
                }
            }
        }
    }

    if(drawSaturationLine && saturationLine > 0) {
        float dTheta = radians(0.5);
        float satSquarted = pow(saturationLine, 2);
        float lightestChroma = sqrt(satSquarted / (1 - satSquarted));
        float theta = atan(1 / lightestChroma);
        float x1 = 1 / tan(theta + dTheta);
        float x2 = 1 / tan(theta - dTheta);

        stroke(128);
        line(0, 0, x1 * resX, resY);
        line(0, 0, x2 * resX, resY);
    }
}

void drawGamutBorder(float scaleX) {
    noFill();
    stroke(0);
    strokeWeight(2);

    beginShape();
    vertex(0, 0);
    for(int lightnessY = 0; lightnessY < resY; lightnessY++) {
        vertex(scaleX * gamutVertices[lightnessY] + scaleX, lightnessY);
    }
    vertex(0, resY);
    endShape(CLOSE);
}

boolean withinDist(float a, float b, float d) {
    // Is a within d distance of b?
    if(a < b + d && a > b - d) {
        return true;
    }
    return false;
}

// float maxChroma(float lightness) {
    // TODO
// }

float toLuminance(float r, float g, float b) {
    float linearLuminance = 0.2126 * r + 0.7152 * g + 0.0722 * b;

    return linearLuminance;
}

float toPerceivedLightness(float r, float g, float b) {
    // float lightness = 0.299 * r + 0.587 * g + 0.114 * b;
    float lightness = sqrt(pow(0.299 * r, 2) + pow(0.587 * g, 2) + pow(0.114 * b, 2));

    return lightness;
}
