///|
pub struct TodoItem {
  id : Int
  description : String
  mut completed : Bool
}

///|
pub fn TodoItem::new(id : Int, description : String) -> TodoItem {
  TodoItem::{ id, description, completed: false }
}

///|
pub fn TodoItem::mark_done(self : TodoItem) -> Unit {
  self.completed = true
}

///|
pub fn TodoItem::load_tasks() -> Array[TodoItem] {
  let path_2 = "./integration_test_tasks.json"
  let tasks = try? @fs.read_file_to_string(path_2)
  match tasks {
    Err(_) => Array::new()
    Ok(tasks) =>
      //let content = try? @json5.parse(tasks)
      to_array_json(tasks)
    //   match tasks {
    //     Err(_) => Array::new()
    //     Ok(content) => to_array_json(content.to_string())
    //   }
  }
}

///|
/// 展示所有的任务
pub fn list_tasks(tasks : Array[TodoItem]) -> Unit {
  let tmp : Array[Json] = tasks.map(fn(item) { todo_item_to_json(item) })
  println(tmp.to_string())
}

///|
/// 展示完成的任务
pub fn done_tasks(tasks : Array[TodoItem]) -> Unit {
  for iter in tasks {
    if iter.completed == true {
      println("已完成： \{iter.description}")
    }
  }
}

///|
/// 展示未完成的任务
pub fn doing_tasks(tasks : Array[TodoItem]) -> Unit {
  for iter in tasks {
    if iter.completed == false {
      println("未完成： \{iter.description}")
    }
  }
}

///|
/// 添加任务
pub fn add_tasks(
  tasks : Array[TodoItem],
  description : String,
) -> Array[TodoItem] {
  // compute next id by scanning existing tasks without consuming the array
  let mut max_id = 0
  let mut i = 0
  while i < tasks.length() {
    if tasks[i].id > max_id {
      max_id = tasks[i].id
    }
    i = i + 1
  }
  let next_id = max_id + 1
  let task = TodoItem::new(next_id, description)
  tasks.push(task)
  // 保存修改后的数组
  TodoItem::save_tasks(todo_array_to_json(tasks))
  tasks // 返回修改后的数组
}

///|
/// 删除任务(表示为完成)
pub fn del_tasks(tasks : Array[TodoItem], id : Int) -> Unit {
  tasks[id - 1].mark_done()
  TodoItem::save_tasks(todo_array_to_json(tasks))
}

///|
pub fn TodoItem::save_tasks(tasks : Json) -> Unit {
  let a = tasks.to_string()
  let _ = try? @fs.write_string_to_file("./integration_test_tasks.json", a)

}

///|
pub fn TodoItem::load_tasks_from(path : String) -> Array[TodoItem] {
  let tasks = try? @fs.read_file_to_string(path)
  match tasks {
    Err(_) => Array::new()
    Ok(tasks) => to_array_json(tasks)
  }
}

///|
fn main {

}
