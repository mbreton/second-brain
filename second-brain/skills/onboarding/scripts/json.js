// Small JSON tool for the second brain setup scripts.
// Written in JavaScript for Automation, which ships with macOS: nothing to install.
//
//   osascript -l JavaScript json.js <command> <file> [value] [key…]
//
//   valid   FILE                  exit 0 if the file is valid JSON
//   get     FILE KEY…             print the value as JSON
//   text    FILE KEY…             print the value as is (string)
//   lines   FILE KEY…             items of an array, or keys of an object, one per line
//   equals  FILE VALUE KEY…       exit 0 if the current value is identical to VALUE
//   set     FILE VALUE KEY…       replace or create the value (creates the file if missing)
//   append  FILE ARRAY KEY…       append to the array the items it does not contain yet
//   delete  FILE KEY…             remove the key (nothing to do if it is missing)
//
// Keys are given one per argument (mcpServers second-brain-fichiers); with no key, the command
// applies to the root of the file. VALUE and ARRAY are JSON.
// The file is rewritten in one go (2-space indent): never left half written.
// Exit codes: 0 success, 1 cannot write, 2 usage, 3 unreadable file or invalid JSON, 4 missing key.

ObjC.import('Foundation');
ObjC.import('stdlib');

function writeStream(stream, text) {
  stream.writeData($(text).dataUsingEncoding($.NSUTF8StringEncoding));
}

function quit(code, message) {
  if (message) writeStream($.NSFileHandle.fileHandleWithStandardError, 'json.js: ' + message + '\n');
  $.exit(code);
}

function print(text) {
  writeStream($.NSFileHandle.fileHandleWithStandardOutput, text + '\n');
  $.exit(0);
}

function readFile(path, ifMissing) {
  var content = ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(path, $.NSUTF8StringEncoding, null));
  if (content === undefined || content === null) {
    if (ifMissing !== undefined) return ifMissing;
    quit(3, 'unreadable file: ' + path);
  }
  try {
    return JSON.parse(content);
  } catch (e) {
    quit(3, 'invalid JSON: ' + path);
  }
}

function writeFile(path, object) {
  var ok = $(JSON.stringify(object, null, 2) + '\n')
    .writeToFileAtomicallyEncodingError(path, true, $.NSUTF8StringEncoding, null);
  if (!ok) quit(1, 'cannot write: ' + path);
}

function isObject(v) {
  return v !== null && typeof v === 'object' && !Array.isArray(v);
}

function find(object, keys) {
  for (var i = 0; i < keys.length; i++) {
    if (object === null || typeof object !== 'object' || !Object.prototype.hasOwnProperty.call(object, keys[i])) return undefined;
    object = object[keys[i]];
  }
  return object;
}

// Parent of the last key, creating the missing intermediate objects.
function parentOf(root, keys) {
  var object = root;
  for (var i = 0; i < keys.length - 1; i++) {
    if (!isObject(object[keys[i]])) object[keys[i]] = {};
    object = object[keys[i]];
  }
  return object;
}

function parseValue(text) {
  try {
    return JSON.parse(text);
  } catch (e) {
    quit(2, 'invalid JSON value: ' + text);
  }
}

function run(argv) {
  var command = argv[0];
  var path = argv[1];
  if (!command || !path) quit(2, 'usage: json.js <command> <file> [value] [key…]');

  var root, keys, value, current;
  switch (command) {
    case 'valid':
      readFile(path);
      quit(0);
      break;

    case 'get':
    case 'text':
    case 'lines':
      root = readFile(path);
      current = find(root, argv.slice(2));
      if (current === undefined) quit(4);
      if (command === 'get') print(JSON.stringify(current, null, 2));
      if (command === 'text') print(typeof current === 'string' ? current : JSON.stringify(current));
      if (Array.isArray(current)) print(current.map(function (e) { return typeof e === 'string' ? e : JSON.stringify(e); }).join('\n'));
      if (isObject(current)) print(Object.keys(current).join('\n'));
      quit(2, 'neither an array nor an object: ' + argv.slice(2).join(' '));
      break;

    case 'equals':
      if (argv.length < 3) quit(2, 'usage: json.js equals <file> <value> [key…]');
      value = parseValue(argv[2]);
      current = find(readFile(path, {}), argv.slice(3));
      quit(JSON.stringify(current) === JSON.stringify(value) ? 0 : 4);
      break;

    case 'set':
      if (argv.length < 3) quit(2, 'usage: json.js set <file> <value> [key…]');
      value = parseValue(argv[2]);
      keys = argv.slice(3);
      if (keys.length === 0) {
        writeFile(path, value);
      } else {
        root = readFile(path, {});
        if (!isObject(root)) quit(3, 'the root is not an object: ' + path);
        parentOf(root, keys)[keys[keys.length - 1]] = value;
        writeFile(path, root);
      }
      quit(0);
      break;

    case 'append':
      if (argv.length < 3) quit(2, 'usage: json.js append <file> <array> [key…]');
      value = parseValue(argv[2]);
      if (!Array.isArray(value)) quit(2, 'append expects a JSON array');
      keys = argv.slice(3);
      root = readFile(path, keys.length === 0 ? [] : {});
      current = keys.length === 0 ? root : find(root, keys);
      if (current === undefined) {
        current = [];
        parentOf(root, keys)[keys[keys.length - 1]] = current;
      }
      if (!Array.isArray(current)) quit(3, 'not an array: ' + (keys.join(' ') || 'root'));
      value.forEach(function (e) {
        var present = current.some(function (a) { return JSON.stringify(a) === JSON.stringify(e); });
        if (!present) current.push(e);
      });
      writeFile(path, root);
      quit(0);
      break;

    case 'delete':
      keys = argv.slice(2);
      if (keys.length === 0) quit(2, 'delete expects at least one key');
      root = readFile(path, null);
      if (root === null) quit(0);
      var parent = find(root, keys.slice(0, -1));
      if (isObject(parent) && Object.prototype.hasOwnProperty.call(parent, keys[keys.length - 1])) {
        delete parent[keys[keys.length - 1]];
        writeFile(path, root);
      }
      quit(0);
      break;

    default:
      quit(2, 'unknown command: ' + command);
  }
}
