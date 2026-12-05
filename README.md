# pearl-grader

<img width="2389" height="300" alt="pearl_banner" src="https://github.com/user-attachments/assets/5b75e02d-d8cc-43b3-adda-2084bcedfcbc" />

*Banner adapted from "Various pearls" by Masayuki Kato, licensed under [CC BY-SA 3.0] via Wikimedia Commons.*

## Aim and Target Audience

This program is intended for gemologists and geologists tasked with grading pearls. Gemologists assess shape, lustre, colour, and surface quality to determine specimen quality and value. However, this process requires in-person usage of laboratory equipment and there is little universality between grading systems of different labs. This program gives a fast, repeatable assessment using the 2021 World Jewellery Confederation Pearl Guide (CIBJO, 2021) to address these limitations.

## Instructions

Prerequisites: MATLAB R2026a or later, with the Image Processing Toolbox installed.

1.	Click the ‘Load photo’ button in the top-left corner and select a PNG, JPEG, TIFF or BMP file to upload. The image should be of a singular pearl with no other objects in frame. There should be a plain, dark background for white/light pearls and a plain, light background for black pearls.
<p align="center">
<img width="127" height="55" alt="load_image" src="https://github.com/user-attachments/assets/ea356d25-24b9-406e-9f7a-40a350af919e" />
</p>

2. Tick the qualities to be evaluated in the ‘Factors’ box in the bottom-left corner. Minimum 1, maximum 4 ticks. Any combination of factors can be assessed at once.
<p align="center">
<img width="483" height="163" alt="evaluate" src="https://github.com/user-attachments/assets/79257271-ce65-4e61-b7ef-e45e73f7253a" />
</p>

3.	Click the ‘Go’ button in the top-left corner.
<p align="center">
<img width="94" height="50" alt="go" src="https://github.com/user-attachments/assets/3c5cb7f4-07f6-4c55-ae39-eeb6af705beb" />
</p>

4.	If needed, adjust the Detection Threshold in the ‘Advanced’ box in the bottom-right corner. It is only required if the green line around the pearl does not appear to fit the pearl outline properly.
<p align="center">
<img width="762" height="156" alt="detection" src="https://github.com/user-attachments/assets/628f1ee9-cc1d-4135-8f1d-9100918c515c" />
</p>

5.	Read the results displayed in the ‘Grade card’, and check for any warnings. Assess the outline, blemishes, and reflection denoted by the legend. Click the ‘Save results’ button to obtain an annotated PNG and a CVS file with the grade card.
<p align="center">
<img width="1241" height="775" alt="example" src="https://github.com/user-attachments/assets/7eb27266-2d9c-48a6-b1a4-49c83dff56cb" />
</p>

## Category Definitions and Design Choices

Classifications of pearls depend on numerical thresholds in image processing. Some thresholds are from the World Jewellery Confederation Pearl Guide (CIBJO, 2021), and some are my own choices based on the categories set out by this guide.

### Shape

| Quality       | Definition                                                       | Reasoning                                                        |
| ------------- | ---------------------------------------------------------------- | ---------------------------------------------------------------- |
| Round         | Difference between smallest and largest diameter <= 5%           | Based on World Jewellery Confederation Pearl Guide (CIBJO, 2021) |
| Partial round | Difference between smallest and largest diameter <= 15% and > 6% | Middle point between round and oval                              |
| Drop          | One edge is narrower than the opposite edge by > 0.15%           | To differentiate between drop shapes and symmetrical ovals       |
| Baroque       | Solidity < 0.96                                                  | Other shapes have defined solidity >= 0.97                       |

Where:

$$\text{Solidity} = \frac{\text{Area of the pearl's visible surface}}{\text{Area of its convex hull}}$$

### Lustre

| Quality | Threshold  | Reasoning |
| ---------------| ------------- | ------------- |
| Dull | Reflection strength <= 0.15 | Design choice based on synthetic images and CIBJO categories |
| Fair | Reflection strength is > 0.15 and < 0.45 | Design choice based on synthetic images and CIBJO categories |
| Good | Reflection strength <= 0.45, and sharpness <= 0.05 | Design choice based on synthetic images and CIBJO categories |
| Excellent | Reflection strength <= 0.45, and sharpness > 0.05 | Design choice based on synthetic images and CIBJO categories |
| What counts as a blemish? | When the change between neighbouring pixels is >= 8 lightness units | To avoid classifying the natural nacre texture and any JPEG noise as blemishes. |

Good vs excellent depends on sharpness in the World Jewellery Confederation Pearl Guide (CIBJO, 2021). It describes good lustre as being bright but with limited sharpness. Excellent lustre is described as having sharp, mirror-like reflections.

Where:

$$\text{Reflection strength} = \frac{A}{100 - L^*_{\text{body}}}$$

$A$ is the height of the reflection above the surrounding pearl surface in L\* units, $L^*_{\text{body}}$ is the typical lightness of the pearl's body, and $100$ is the lightness of pure white.

$$\text{sharpness} = \frac{\text{Reflection height}}{\text{Brightness gradient at reflection's edge}}$$

### Surface quality (blemish percentages)

| Quality | Threshold  | Reasoning |
| ---------------| ------------- | ------------- |
| Clean | Blemishes are < 0.5% of total surface area | Design choice based on synthetic images and CIBJO categories |
| Lightly blemished | Blemishes are > 0.5% and < 2% of total surface area | Design choice based on synthetic images and CIBJO categories |
| Moderately blemished | Blemishes are < 2% and < 5% of total surface area | Design choice based on synthetic images and CIBJO categories |
| Heavily blemished | Blemishes are >= 5% of total surface area | Design choice based on synthetic images and CIBJO categories |

### Colour

The CIBJO colour palette provides 31 named pearl colours. When the uploaded pearl image is > 10 colour units away from the closest CIBJO colour, the program designates a generic colour name to it.

Where:

$$\text{Colour difference} = = \sqrt{(\text{Difference in lightness})^2 + (\text{Difference in green–red})^2 + (\text{Difference in blue–yellow})^2}$$

## Synthetic Images

Synthetic test images are provided under the folder synthetic-test-images.

Below is a list of which synthetic images can be used to illustrate the detection of which quality using the program: 

* **Surface quality** (B1 to B4)
    - Clean blemished
    - Lightly blemished
    - Moderately blemished
    - Heavily blemished
* **Colour** (C1 to C5)
    - Cream
    - Golden
    - Light Brown
    - Pink
    - Silver
* **Lustre** (L1 to L4)
    - Excellent
    - Good
    - Fair
    - Dull
* **Shape** (S1 to S5)
    - Round
    - Partial-round
    - Oval
    - Drop
    - Baroque
* **Orientation** (O1)
    - Oval pearl rotated 35 degrees
* **Colour correction** (CC1, CC2, NCC1, NCC2)
    - Dark pearl on a colour corrected light background
    - Gold pearl on a colour corrected golden background
    - Warm light pearl on a black background, no colour correction needed
    - Dark pearl on a black background, no colour correction needed

## Limitations

* **Only 1 side assessed, but grade requires using both hemispheres** – the other side of the pearl may present differing surface qualities of blemishes, colours, and lustres.
* **Low contrast between the pearl and the background** – when dark pearls on dark backgrounds, or light pearls on light backgrounds were used, the program struggled to detect the pearl outline and consequently calculate shape and sphericity.
* **Pearls metal-worked into jewellery** – while the program detected the main pearl when several specimens were included in the same frame, it struggled to ignore gold settings and chains, commonly used in pearl jewellery.
* **Shadows obscuring pearl edge, especially tinted shadows** – when shadows obscured the boundary between the pearl and the surface it was placed on, the program struggled to detect the outline accurately.
* **Lighting sensitivity** – detecting an accurate lustre requires a singular light source to be illuminating the frame. Under soft, diffuse lighting, every pearl is deemed dull.

## AI use

AI model Claude Opus 5.5 was used to assist in writing code and used for troubleshooting.

## Reference List

CIBJO Pearl Commission. (2021). *CIBJO guide for classifying natural pearls and cultured pearls*. The World Jewellery Confederation (CIBJO). <https://cibjo.org/wp-content/uploads/2022/08/CIBJO-Guide-for-Classifying-Natural-Pearls-and-Cultured-Pearls.pdf>

"Various pearls" by Masayuki Kato, licensed under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), via [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Various_pearls.jpg).

## Acknowledgements

This project has been completed as part of my coursework (2026/27) at the University of Coimbra.

## Contact Details

Email: ishitachn@gmail.com

Project link: https://github.com/typhlosion-0/pearl-grader
