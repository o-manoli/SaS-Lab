FROM python:3.12-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends qpdf \
 && rm -rf /var/lib/apt/lists/* \
 && pip install --no-cache-dir pypdf reportlab

WORKDIR /opt/labtools
COPY stamp_pdf.py merge_report.sh ./
RUN chmod +x merge_report.sh stamp_pdf.py \
 && sed -i 's/\r$//' merge_report.sh stamp_pdf.py

# Mount your D:\temp\<myname>\Safety_Lab folder to /data
WORKDIR /data
ENTRYPOINT ["/opt/labtools/merge_report.sh"]
CMD ["/data"]
