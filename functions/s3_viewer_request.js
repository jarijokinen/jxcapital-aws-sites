function handler(event) {
  var request = event.request;
  var host = request.headers.host.value.replace(/^www\./, "");

  if (host === "jxcapital.fi") {
    return {
      statusCode: 301,
      statusDescription: "Moved Permanently",
      headers: {
        location: { value: "https://jxcapital.com" },
      },
    };
  }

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
