# Image Processing GUI 

This project is a MATLAB Graphical User Interface (GUI) that allows users to upload an image and apply basic image-processing operations.  
It was developed as part of **CSC478: Digital Image Processing** at **King Saud University**.

---

## Features
### Basic Operations
- Upload Image  
- Convert to Gray  
- Convert to Binary (manual global threshold)  
- Reset to Original Image  

### Advanced Operations
- Show Histogram (auto-detects binary and grayscale)  
- Complement Image  
- Edge Detection (manual Sobel operator)  

---

## Testing & Observations
- Grayscale images produced correct intensity reduction.  
- Binary images contained only values 0 and 255, resulting in a characteristic two-bar histogram.  
- Histograms initially looked dark due to MATLAB theme; fixed by using a white figure background.  
- Complement and edge detection behaved as expected and matched the mathematical definitions.  
- Reset restored the original image successfully.  

---
## GUI Preview

Below is a preview of the final MATLAB GUI layout used in this project:

![99035694-CFFF-4870-A2FA-2177E7E0E2D2_1_201_a](https://github.com/user-attachments/assets/6b4edb3e-6dc2-4ba9-9805-2a26449cf2fb)

The interface includes:
- A **Basic Operation** panel on the left  
- An **Advanced Operation** panel at the bottom  
- A main **image display area** on the right  
- Clearly labeled and color-coded buttons matching the project specification

This preview demonstrates the actual design and functionality of the GUI when running the `imwithgui` application.


## How to Run
1. Download or clone the repository.  
2. Open MATLAB.  
3. Ensure `imwithgui.m` is in your working directory.  
4. Run the following command:
   ```matlab
   imwithgui
