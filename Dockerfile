FROM python:3.10.18-alpine as base

# >3.10 has optimizations that break shared memory of variables
# IF you are updating the version of Python, it will need EXTENSIVE testing
#FROM python:3.11.3-alpine as base

FROM base as builder
RUN apk --no-cache add --update alpine-sdk libffi libffi-dev musl-dev openssl-dev tzdata coreutils

RUN mkdir /install
WORKDIR /install

FROM base

#--no-cache 
RUN apk update && apk add --update tzdata libmagic alpine-sdk libffi libffi-dev musl-dev openssl-dev coreutils

COPY --from=builder /install /usr/local
COPY requirements.txt /requirements.txt
RUN pip3 install -r /requirements.txt --verbose --progress-bar=off 

RUN mkdir -p /app/walkoff_app_sdk
COPY shuffle_sdk/shuffle_sdk.py /app/walkoff_app_sdk/app_base.py
COPY shuffle_sdk/shuffle_sdk.py /app/walkoff_app_sdk/shuffle_sdk.py
# Create __init__.py that prefers app_base but falls back to shuffle_sdk for legacy
RUN echo "try:" > /app/walkoff_app_sdk/__init__.py && \
    echo "    from .app_base import AppBase, csv_parse  # type: ignore" >> /app/walkoff_app_sdk/__init__.py && \
    echo "except ImportError:" >> /app/walkoff_app_sdk/__init__.py && \
    echo "    from .shuffle_sdk import AppBase, csv_parse" >> /app/walkoff_app_sdk/__init__.py && \
    echo "__all__ = [\"AppBase\", \"csv_parse\"]" >> /app/walkoff_app_sdk/__init__.py && \
    echo "__version__ = '0.0.26'" >> /app/walkoff_app_sdk/__init__.py

# Set PYTHONPATH to ensure walkoff_app_sdk can be imported
ENV PYTHONPATH=/app

WORKDIR /app
