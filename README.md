# pearl-grader


## Aim and Target Audience

This program is intended for gemologists and geologists tasked with grading pearls. Gemologists assess shape, lustre, colour, and surface quality to determine specimen quality and value. However, this process requires in-person usage of laboratory equipment and there is little universality between grading systems of different labs. This program gives a fast, repeatable assessment using the 2021 World Jewellery Confederation Pearl Guide (CIBJO, 2021) to address these limitations.

## Instructions

Prerequisites: MATLAB R2026a or later, with the Image Processing Toolbox installed.

1.	Click the ‘Load photo’ button in the top-left corner and select a PNG, JPEG, TIFF or BMP file to upload. The image should be of a singular pearl with no other objects in frame. There should be a plain, dark background for white/light pearls and a plain, light background for black pearls.
2.	Tick the qualities to be evaluated in the ‘Factors’ box in the bottom-left corner. Minimum 1, maximum 4 ticks. Any combination of factors can be assessed at once.
3.	Click the ‘Go’ button in the top-left corner.
4.	If needed, adjust the Detection Threshold in the ‘Advanced’ box in the bottom-right corner. It is only required if the green line around the pearl does not appear to fit the pearl outline properly.
5.	Read the results displayed in the ‘Grade card’, and check for any warnings. Assess the outline, blemishes, and reflection denoted by the legend. Click the ‘Save results’ button to obtain an annotated PNG and a CVS file with the grade card.

## Synthetic Images

Synthetic test images are provided under the folder synthetic-test-images.

Below is a list of which synthetic images can be used to illustrate the detection of which quality using the program: 

* Surface quality (B1 to B4)
    - Clean blemished
    - Lightly blemished
    - Moderately blemished
    - Heavily blemished
* Colour (C1 to C5)
    - Cream
    - Golden
    - Light Brown
    - Pink
    - Silver
* Lustre (L1 to L4)
    - Excellent
    - Good
    - Fair
    - Dull
* Shape (S1 to S5)
    - Round
    - Partial-round
    - Oval
    - Drop
    - Baroque
* Orientation (O1)
    - Oval pearl rotated 35 degrees
* Colour correction (CC1, CC2, NCC1, NCC2)
    - Dark pearl on a colour corrected light background
    - Gold pearl on a colour corrected golden background
    - Warm light pearl on a black background, no colour correction needed
    - Dark pearl on a black background, no colour correction needed

## Limitations

* Only 1 side assessed, but grade requires using both hemispheres – the other side of the pearl may present differing surface qualities of blemishes, colours, and lustres.
* Low contrast between the pearl and the background – when dark pearls on dark backgrounds, or light pearls on light backgrounds were used, the program struggled to detect the pearl outline and consequently calculate shape and sphericity.
* Pearls metal-worked into jewellery – while the program detected the main pearl when several specimens were included in the same frame, it struggled to ignore gold settings and chains, commonly used in pearl jewellery.
* Shadows obscuring pearl edge, especially tinted shadows – when shadows obscured the boundary between the pearl and the surface it was placed on, the program struggled to detect the outline accurately.
* Lighting sensitivity – detecting an accurate lustre requires a singular light source to be illuminating the frame. Under soft, diffuse lighting, every pearl is deemed dull.

## AI use

AI model Claude Opus 5.5 was used to assist in writing code and used for troubleshooting.

## Reference List

CIBJO Pearl Commission. (2021). CIBJO guide for classifying natural pearls and cultured pearls. The World Jewellery Confederation (CIBJO). https://cibjo.org/wp-content/uploads/2022/08/CIBJO-Guide-for-Classifying-Natural-Pearls-and-Cultured-Pearls.pdf

## Acknowledgements

This project has been completed as part of my coursework (2026/27) at the University of Coimbra.

## Contact Details

Email: ishitachn@gmail.com

Project link: https://github.com/typhlosion-0/pearl-grader
