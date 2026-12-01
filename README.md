# Schiller liest Kant

## Project Overview
This is the app repository of the project 'Schiller liest Kant'. The app is the digital edition of the TEI-annotated version of Schiller's personal copy of Kant's 'Kritik der Urteilskraft' edited by Niklas Sommer (University of Jena). The digital edition was created by Torsten Roeder an Pia Geißel based on the editor's TEI transcription.

The website is available at: https://schiller-liest-kant.de

## Installation
For contributing to the project on a local machine, clone this repo or create a fork:

```bash
# a personal access token, SSH or usage of gitCLI is necessary 
git clone https://github.com/yourusername/schiller-liest-kant.git
```

or use the git app.

## Usage
To create a new version of the website, apply the XSL transformation to the TEI source files as follows:

```bash
slk-site.xml -> xml2html.xsl
slk-edition.xml -> xml2html.xsl
slk-edition.xml -> xml2htmlTable.xsl
slk-praefatio.xml -> xml2html.xsl
```

## License
Creative Commons CC BY-SA 4.0

## Contact
For questions or collaboration, reach out to [carl.august.boettiger@gmail.com].

