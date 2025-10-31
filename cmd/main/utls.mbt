///|
fn to_item_from_json(json : Json) -> TodoItem? {
  match json {
    Json::Object(obj) => {
      let id_opt = match obj.get("id") {
        Some(Json::Number(n)) => Some(n.to_int()) // 将浮点数转为整数
        _ => return None
      }
      let description_opt = match obj.get("description") {
        Some(Json::String(s)) => Some(s)
        _ => return None
      }
      let completed_opt = match obj.get("completed") {
        Some(Json::True) => Some(true)
        Some(Json::False) => Some(false)
        _ => return None
      }
      let id = id_opt.unwrap()
      let description = description_opt.unwrap()
      let completed = completed_opt.unwrap()
      Some(TodoItem::{ id, description, completed })
    }
    _ => None
  }
}

///|
fn to_array_json(json_array_string : String) -> Array[TodoItem] {
  let v = try? @json5.parse(json_array_string)
  match v {
    Ok(v) =>
      // 解析成功！现在可以进行断言或打印
      for x in v.as_array() {
        let a : Array[TodoItem] = Array::new(capacity=100)
        for y in x {
          a.push(to_item_from_json(y).unwrap())
        }
        return a
      } else {
        return Array::new()
      }
    // 一个好的测试应该在这里有一个断言，例如：
    // assert_eq(v, 期望的 Json 结构)
    Err(err) =>
      // 如果代码修正后，这个分支就不应该被执行了。
      // 在测试中，如果一个预期成功的操作失败了，应该调用 fail()
      Array::new()
  }
}

///|
fn todo_item_to_json(item : TodoItem) -> Json {
  Json::object(
    Map::from_array([
      ("id", Json::number(item.id.to_double())),
      ("description", Json::string(item.description)),
      (
        "completed",
        if item.completed {
          Json::boolean(true)
        } else {
          Json::boolean(false)
        },
      ),
    ]),
  )
}

///|
/// 将 Array[TodoItem] 转换为一个 Json::Array
fn todo_array_to_json(items : Array[TodoItem]) -> Json {
  // 使用 `map` 将数组中的每个 TodoItem 转换为 Json::Object
  let json_objects : Array[Json] = items.map(fn(item) {
    todo_item_to_json(item)
  })
  // 将转换后的 Json::Object 数组包装在 Json::Array 中
  Json::array(json_objects)
}

///|
fn print_help() -> Unit {
  println("======= MoonBit 任务管理器 =======")
  println("用法: moon run -- <命令> [参数]")
  println("")
  println("命令:")
  println("  list              - 查看所有任务")
  println("  add \"<任务描述>\"  - 添加一个新任务")
  println("  done <任务ID>       - 将一个任务标记为完成")
  println("  completed         - 查看所有已完成的任务")
  println("  doing             - 查看所有未完成的任务")
  println("  help              - 显示此帮助信息")
  println("==================================")
}
