function handler(event) {
  var request = event.request;

  if (request.headers.host.value.startsWith("www.")) {
    return {
      statusCode: 301,
      statusDescription: "Moved Permanently",
      headers: {
        location: {
          value:
            "https://" +
            request.headers.host.value.replace(/^www\./, "") +
            request.uri,
        },
      },
    };
  }

  if (request.uri.endsWith("/")) {
    request.uri += "index.html";
  } else if (!request.uri.includes(".")) {
    request.uri += "/";
    return {
      statusCode: 301,
      statusDescription: "Moved Permanently",
      headers: {
        location: { value: request.uri },
      },
    };
  }

  return request;
}
