# Assemble des PDF : merge.py <sortie.pdf> <titre> <entrée.pdf>... (pypdf, lancé dans un conteneur Python par build.sh)
import sys
from pypdf import PdfReader, PdfWriter

out, title, *sources = sys.argv[1:]
writer = PdfWriter()
for source in sources:
    for page in PdfReader(source).pages:
        writer.add_page(page)
writer.add_metadata({'/Title': title})
writer.write(out)
print(out, len(writer.pages), 'pages')
