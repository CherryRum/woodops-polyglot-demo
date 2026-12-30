use std::env;
use std::fs;
use std::io::{self, BufRead, BufReader, Read, Write};
use std::net::{TcpListener, TcpStream};
use std::time::Duration;

fn serve(mut stream: TcpStream, health: &str) -> io::Result<()> {
    stream.set_read_timeout(Some(Duration::from_secs(3)))?;
    stream.set_write_timeout(Some(Duration::from_secs(3)))?;
    let mut input = BufReader::new((&stream).take(8192));
    let mut line = String::new();
    input.read_line(&mut line)?;
    let mut fields = line.split_whitespace();
    let method = fields.next();
    let path = fields.next().unwrap_or("").split('?').next();
    let (status, body) = match (method, path) {
        (Some("GET"), Some("/") | Some("/health") | Some("/healthz")) => ("200 OK", health),
        (Some("GET"), _) => ("404 Not Found", ""),
        _ => ("405 Method Not Allowed", ""),
    };
    loop {
        line.clear();
        if input.read_line(&mut line)? == 0 {
            return Ok(());
        }
        if line == "\r\n" || line == "\n" {
            break;
        }
    }
    write!(stream,
        "HTTP/1.1 {status}\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
        body.len())
}

fn main() -> io::Result<()> {
    let port: u16 = env::var("PORT").unwrap_or_else(|_| "18403".into()).parse().expect("PORT");
    let server = TcpListener::bind(("127.0.0.1", port))?;
    let revision = fs::read_to_string("COMMIT")?;
    let commit = revision.trim();
    let runtime = env!("RUSTC_VERSION");
    let body = format!("{{\"status\":\"ok\",\"language\":\"rust\",\"commit\":\"{commit}\",\"runtime\":\"{runtime}\"}}\n");
    println!("rust {commit} listening on 127.0.0.1:{port}");
    for stream in server.incoming() {
        if let Err(err) = stream.and_then(|s| serve(s, &body)) {
            eprintln!("request failed: {err}");
        }
    }
    Ok(())
}
