using System;
using System.IO;
using System.Net;
using System.Text.Json;

int port = int.Parse(Environment.GetEnvironmentVariable("PORT") ?? "18406");
string commit = File.ReadAllText("COMMIT").Trim();
byte[] body = JsonSerializer.SerializeToUtf8Bytes(new {
    status = "ok", language = "dotnet", commit, runtime = Environment.Version.ToString()
});

using var server = new HttpListener { IgnoreWriteExceptions = true };
server.Prefixes.Add($"http://127.0.0.1:{port}/");
server.Start();
Console.WriteLine($"dotnet {commit} listening on 127.0.0.1:{port}");
while (true)
{
    var request = await server.GetContextAsync();
    using var response = request.Response;
    if (request.Request.HttpMethod != "GET")
        response.StatusCode = 405;
    else if (request.Request.Url?.AbsolutePath is "/" or "/health" or "/healthz")
    {
        response.ContentType = "application/json";
        response.ContentLength64 = body.Length;
        await response.OutputStream.WriteAsync(body);
    }
    else
        response.StatusCode = 404;
}
